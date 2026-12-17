# Auditd Startup-Ordering Investigation

**Project:** NixOS 26.11 Workstation  
**Status:** Startup-ordering correction implemented and build-verified; production runtime validation pending  
**Investigation date:** 2026-12-09  
**Repository:** `~/src/nixos-26.11-workstation`  
**Branch:** `review-fixes`

---

## 1. Executive summary

The investigation examined Linux Audit event losses observed during startup in an isolated NixOS VM.

The strongest evidence points to an early-boot coordination problem between the NixOS audit-rules service and `auditd`:

- In the original VM's historical boot, the kernel reported three audit-loss events caused by `kauditd hold queue overflow`.
- Those events occurred shortly before `auditd` reported that it was listening for events.
- The generated service graph showed `audit-rules-nixos.service` pulled into `sysinit.target`, while `auditd.service` was enabled under `multi-user.target`; the rules service had no dependency on the daemon.
- A separate test VM was configured so the rules service explicitly requires and follows `auditd.service`, as well as following `systemd-tmpfiles-setup.service`.
- Two normal boots of that corrected test VM completed with `auditctl` reporting `lost=0`, no `audit_log_lost` probe hits, and no kernel `kauditd hold queue overflow` messages.
- The same ordering correction was applied to the production workstation module. The desktop configuration evaluated successfully, its full system build succeeded, and the generated unit in the built system contains the expected dependencies.

**Conclusion:** The service-ordering correction is technically validated in an isolated VM and build-verified in the production candidate. It is not yet proven on the production workstation because the candidate has deliberately not been activated. The investigation should remain open for post-install/runtime verification.

## 2. Scope and safety boundaries

This investigation was limited to Linux Audit startup ordering and loss observability.

Important constraints followed:

- The production workstation configuration was not activated.
- The original investigation VM and its historical journal were preserved.
- Neither VM disk was deleted, resized, converted, or otherwise intentionally modified as part of this documentation.
- No deliberate audit-overload test was performed.
- The QEMU VMs ran with TCG software emulation; BIOS virtualization was not enabled or changed.
- No passwords or credentials are included in this report.

## 3. Environment

### 3.1 Original investigation VM

- NixOS: `26.11.20261203.dd3cfca`
- Kernel: `6.18.66`
- auditd: `4.2.1`
- QEMU execution: TCG software emulation
- VM disk: `/home/akz/.cache/nixos-audit-vm/nixos.qcow2`
- Host SSH forwarding port: `2222`

The original VM was kept running during the later production evaluation/build work so that its historical evidence remained available.

### 3.2 Separate corrected-ordering test VM

- NixOS: `26.11.20261203.dd3cfca`
- Kernel: `6.18.66`
- auditd: `4.2.1`
- QEMU execution: TCG software emulation
- VM disk: `/home/akz/VMs/nixos-audit-vm/nixos-audit-vm.qcow2`
- Host SSH forwarding port: `2223`
- Configuration: `tests/audit-vm/`
- Flake configuration: `nixosConfigurations.audit-vm`

The test VM imports the production `modules/security/auditd.nix` module and adds VM-only test instrumentation and ordering configuration.

## 4. Original observed failure

The relevant historical boot ID was:

`4e9d46af206f4aa8b13e04bb1818a251`

The original VM's kernel journal recorded three audit-loss events:

| Approximate uptime | Kernel evidence |
|---|---|
| 52.867 s | `audit_lost=33`, `kauditd hold queue overflow` |
| 52.870 s | `audit_lost=34`, `kauditd hold queue overflow` |
| 52.877 s | `audit_lost=35`, `kauditd hold queue overflow` |

The `auditd` startup timeline in that boot was:

| Uptime | Event |
|---|---|
| 52.427181 s | systemd starts `auditd.service` |
| 52.867–52.877 s | Three kernel audit-loss reports |
| 53.067540 s | auditd reports `No plugins found` |
| 53.107989 s | auditd reports `Init complete, auditd 4.2.1 listening for events` |
| 53.144395 s | systemd reports `auditd.service` started |

The three explicit loss events therefore occurred roughly 230 ms before auditd reported that it was listening.

The nearby `iptables` syscall context is a lead for further investigation, not proof that `iptables` caused the losses.

### Important diagnostic distinctions

- `audit_lost=33`, `34`, and `35` are explicit kernel-reported audit-loss values in the observed messages.
- `kauditd hold queue overflow` identifies the reported loss mechanism.
- `kauditd_printk_skb: callbacks suppressed` is a separate kernel diagnostic. Its suppression count must not be treated as an audit-record loss count.
- The audit backlog limit (`1024`) is not evidence that the configured audit backlog filled. The observed kernel message specifically reports a `kauditd` hold-queue overflow.
- The original VM's later boot had `enabled=1`, an active auditd PID, `lost=0`, and `backlog=0`; that later clean state does not erase the earlier historical loss evidence.

## 5. Original systemd service graph

The original generated `auditd.service` included a package-level `Wants=audit-rules.service` reference and ordering directives including `Before=sysinit.target audit-rules.service`. The referenced `audit-rules.service` did not exist in the generated system.

The actual NixOS rules unit was `audit-rules-nixos.service`:

- `WantedBy=sysinit.target`
- `Before=sysinit.target shutdown.target`
- `DefaultDependencies=false`
- `After=systemd-journald.socket system.slice`
- No dependency on `auditd.service`

The daemon was enabled under `multi-user.target`.

This meant the actual NixOS rules unit could be scheduled during early system initialization without explicitly waiting for the audit daemon to be ready. The stale package reference to `audit-rules.service` is also worth retaining in the investigation notes, but the confirmed production correction targets the real NixOS unit, `audit-rules-nixos.service`.

## 6. Corrected-ordering test

The separate test VM used the following ordering for `audit-rules-nixos.service`:

```nix
systemd.services.audit-rules-nixos = {
  requires = [ "auditd.service" ];
  after = [
    "systemd-tmpfiles-setup.service"
    "auditd.service"
  ];
};
```

The test VM also used VM-only tracing to observe:

- `audit_log_lost`
- `kauditd_hold_skb`
- The early initrd tracing marker
- Trace probe hit/miss counts
- `auditctl -s` status and backlog/lost counters

### 6.1 First corrected-ordering boot

Generated unit ordering included:

```ini
Requires=system.slice auditd.service
After=auditd.service systemd-tmpfiles-setup.service system.slice systemd-journald.socket
```

Observed timeline:

| Uptime | Event |
|---|---|
| 36.292710 s | auditd service starts |
| 37.648685 s | auditd reports listening for events |
| 37.684940 s | systemd reports auditd started |
| 37.858841 s | audit-rules service starts |
| 39.090781 s | audit-rules service completes |

Audit status at inspection:

- `lost=0`
- `backlog=0`
- `audit_log_lost` probe hits: `0`
- `kauditd_hold_skb` probe hits: `664`
- Probe misses: `0`

The 664 early `kauditd_hold_skb` calls returned `-111` (`ECONNREFUSED`) and stopped before auditd became ready. These calls are not, by themselves, proof that audit records were lost. The loss probe and audit status both remained clean.

### 6.2 Second corrected-ordering boot

After a normal VM reboot, the second boot showed:

- auditd listening at `49.048557 s`
- systemd reported auditd started at `49.077498 s`
- audit-rules service started at `49.217633 s`
- audit-rules service completed at `50.533120 s`
- `auditctl -s`: `enabled=1`, `failure=1`, active PID, `lost=0`, `backlog=0`
- Backlog temporarily peaked at `4` and returned to `0`
- `audit_log_lost` probe hits: `0`
- `kauditd_hold_skb` probe hits: `642`
- Probe misses: `0`
- No `audit_lost` or `kauditd hold queue overflow` message in the kernel journal

### 6.3 Interpretation

Two consecutive normal boots with the corrected ordering completed without observed audit loss. In both boots, audit-rules began after auditd reported that it was listening.

The early `kauditd_hold_skb` calls persisted, with `-111` return values, even in the clean test boots. Therefore, those early calls alone should not be treated as audit-loss events.

This is strong supporting evidence for the ordering correction, but not a controlled proof that ordering alone explains every difference between the original and test VMs. The VMs may differ in startup workload, configuration, and timing. No deliberate overload test was performed.

## 7. Production module correction

The production module is:

`modules/security/auditd.nix`

Its audit settings remain:

```nix
security.audit = {
  enable = true;
  failureMode = "printk";
  backlogLimit = 1024;
  rateLimit = 0;
};

security.auditd.enable = true;
```

The following ordering was added:

```nix
systemd.services.audit-rules-nixos = {
  requires = [ "auditd.service" ];
  after = [
    "systemd-tmpfiles-setup.service"
    "auditd.service"
  ];
};
```

This changes only the dependency/order relationship for the actual NixOS audit-rules unit. It does not change the configured audit backlog limit, failure mode, or rate limit.

## 8. Production candidate validation — 2026-12-09

All checks below were performed against `nixosConfigurations.desktop` from the repository root.

### 8.1 Configuration discovery

```fish
nix eval --json .#nixosConfigurations --apply builtins.attrNames
```

Returned:

```json
[
  "audit-vm",
  "desktop"
]
```

### 8.2 Generated production rules unit

Evaluated:

```fish
nix eval --raw '.#nixosConfigurations.desktop.config.systemd.units."audit-rules-nixos.service".text'
```

Relevant generated directives:

```ini
After=systemd-tmpfiles-setup.service auditd.service
Before=sysinit.target shutdown.target
Requires=auditd.service
```

### 8.3 Generated daemon unit

Evaluated:

```fish
nix eval --raw '.#nixosConfigurations.desktop.config.systemd.units."auditd.service".text'
```

The daemon remained enabled under `multi-user.target` and retained its NixOS-provided `ExecStart`, runtime directory, and log directory settings. The rules unit's `After=auditd.service` supplies the reverse ordering relationship; an explicit `Before=` line in the daemon unit is not required for that ordering.

### 8.4 Full desktop configuration evaluation

```fish
nix eval --raw '.#nixosConfigurations.desktop.config.system.build.toplevel.drvPath'
```

Succeeded and returned:

```text
/nix/store/fkgqx7lgls7260jw31lydb2g2022y0qc-nixos-system-nixos-26.11.20261203.dd3cfca.drv
```

### 8.5 Build plan

```fish
nix build --dry-run .#nixosConfigurations.desktop.config.system.build.toplevel
```

Succeeded. Nix reported 18 derivations in the build plan, including the updated `unit-audit-rules-nixos.service.drv`, generated system units, and the complete system derivation.

### 8.6 Full build

```fish
nix build .#nixosConfigurations.desktop.config.system.build.toplevel
```

Returned successfully without an error.

The resulting `result` symlink resolved to:

```text
/nix/store/34s7ycrr3ck0bza1h25jy2iry2727ss9-nixos-system-nixos-26.11.20261203.dd3cfca
```

The actual generated unit in the built system was inspected:

```fish
grep -E '^(Requires|After|Before)=' result/etc/systemd/system/audit-rules-nixos.service
```

Output:

```ini
After=systemd-tmpfiles-setup.service auditd.service
Before=sysinit.target shutdown.target
Requires=auditd.service
```

**Production candidate result:** evaluation passed, full build passed, and the generated unit in the build output contains the intended ordering.

## 9. Git/worktree state at documentation time

Repository:

`~/src/nixos-26.11-workstation`

Branch:

`review-fixes`

The audit module has both staged and unstaged changes:

- The staged (`A`) content is the original new 12-line audit module.
- The unstaged diff adds the 8-line `systemd.services.audit-rules-nixos` ordering block.
- The file therefore appears as `AM` in `git status --short`.

This was intentional. Do not stage, reset, checkout, or commit the file without the user's explicit instruction.

The wider worktree also contains unrelated staged, unstaged, and untracked work. At the last recorded status:

```text
 M flake.nix
 M home/default.nix
A  hosts/desktop/hardware-configuration.nix
 M modules/core/base-packages.nix
 M modules/core/logging.nix
 M modules/core/storage.nix
 M modules/core/users.nix
 M modules/desktop/greetd.nix
 M modules/hardware/audio.nix
 M modules/networking/default.nix
A  modules/networking/dnscrypt/public-resolvers.md
A  modules/networking/dnscrypt/public-resolvers.md.minisig
 M modules/security/aide.nix
 M modules/security/apparmor.nix
AM modules/security/auditd.nix
 M modules/security/default.nix
 M modules/security/firejail.nix
 M modules/security/kernel.nix
 M modules/security/opensnitch.nix
 M modules/services/systemd-hardening.nix
 M niri/config.kdl
A  tests/audit-vm/README.md
A  tests/audit-vm/authorized_keys.pub
A  tests/audit-vm/configuration.nix
AM tests/audit-vm/vm-variant.nix
?? docs/WORKSTATION-ROADMAP.md
?? nixos-audit-vm.qcow2
```

This is a historical snapshot, not a claim that the worktree has not changed since. Re-run `git status --short` before any future Git operation.

The untracked `nixos-audit-vm.qcow2` artifact must be preserved. It is not to be deleted, moved, staged, or added to Git without explicit approval.

## 10. Remaining work and recommended follow-up

### Before production activation

- Keep the candidate inactive until the user explicitly approves installation/activation.
- Preserve the original VM and its historical journal.
- Keep the separate test VM and its tracing configuration available for future repeatability.
- Review the full Git diff before deciding what to stage or commit.
- Confirm the final installation plan and recovery procedure independently of this audit investigation.

### After installation / when production runtime testing is approved

1. Confirm the active system is running the expected NixOS generation.
2. Inspect the generated active units:
   - `systemctl cat auditd.service`
   - `systemctl cat audit-rules-nixos.service`
3. Inspect actual dependency ordering:
   - `systemctl show audit-rules-nixos.service -p Requires -p After -p Before`
   - `systemctl show auditd.service -p Before -p After`
4. Inspect service state:
   - `systemctl status auditd.service audit-rules-nixos.service`
5. Record audit status:
   - `sudo auditctl -s`
6. Inspect the current boot's kernel journal for explicit loss messages:
   - `journalctl -k -b | grep -E 'audit_lost|kauditd hold queue overflow'`
7. Repeat across several ordinary cold boots and warm reboots; record boot IDs, timestamps, audit status, and any loss messages.
8. Confirm event collection and rules are functioning without generating an artificial overload condition.
9. Add event-loss monitoring to the broader workstation monitoring project. Monitor auditd health, audit status, lost counter changes, backlog pressure, and relevant kernel loss messages. Treat kernel diagnostic suppression messages separately from actual loss counters.

Do not claim the issue is permanently solved solely from the two clean test boots.

## 11. Evidence classification

| Statement | Classification |
|---|---|
| Original kernel logged three `kauditd hold queue overflow` loss events | Directly observed |
| The three losses occurred before auditd reported listening | Directly observed timeline |
| Original rules unit lacked a dependency on auditd | Directly observed generated unit |
| Corrected test VM started rules after auditd listening | Directly observed in two boots |
| Corrected test VM had `lost=0` in two normal boots | Directly observed |
| Production desktop configuration evaluates | Directly verified |
| Production desktop system builds | Directly verified |
| Built production rules unit contains the intended dependencies | Directly verified |
| The ordering correction alone explains all original losses | Not proven |
| Production runtime behaviour after activation | Pending |

---

**Current disposition:** Keep the correction in the production candidate. Mark it **build-verified / runtime-pending**. Preserve the original VM evidence and continue the wider monitoring-health work.
