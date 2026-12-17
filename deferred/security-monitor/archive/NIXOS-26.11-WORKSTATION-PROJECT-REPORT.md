# NixOS 26.11 Workstation — Project Handoff Report

**Report date:** 2026-12-09  
**Repository:** `~/src/nixos-26.11-workstation`  
**Branch:** `review-fixes`  
**Purpose:** Durable project overview and handoff context for continuing work in a fresh ChatGPT conversation.

---

## 1. Executive overview

This project is building a fresh, reproducible NixOS 26.11 workstation for daily use, programming, browsing, and media consumption.

The target is a fast, secure, visually polished, low-maintenance Linux desktop that does not require constant manual repair. The configuration should be declarative, modular, understandable, recoverable, and validated before activation.

The project is not a migration of the old operating system's runtime state. The intended installation is a clean rebuild:

- Recreate the operating system and `/home`.
- Recreate services and application configuration from the repository.
- Do not migrate legacy `/var/lib` or old application runtime state.
- Restore only selected personal files and data from existing backups.
- Treat the Git repository as the authoritative source for system configuration.
- Keep backup/recovery planning separate from copying old machine state.

The candidate configuration has passed a full Nix evaluation and build as of 2026-12-09. It has **not** been activated on the current host. Installation preparation and runtime verification remain outstanding.

## 2. User goals and design constraints

### Primary goals

- Fast, responsive daily workstation.
- Strong security and sensible defaults.
- Stable and predictable operation.
- Low maintenance burden.
- Clean and attractive desktop experience.
- Heavy programming, web browsing, and media consumption.
- Reproducible rebuilds and clear recovery paths.
- Modular configuration that can be understood and maintained over time.

### Design preferences

- Prefer a balanced, lightweight system over maximal feature accumulation.
- Prefer stable, well-supported components.
- Prefer declarative NixOS configuration to manual post-install changes.
- Keep modules small and logically separated.
- Avoid unnecessary overlays, services, background processes, and dependencies.
- Keep security controls useful and testable, not merely numerous.
- Preserve a known-good recovery path.
- Do not activate an unreviewed candidate.

### Installation and data policy

The intended installation is fresh. Do not migrate old `/var/lib`, service databases, or legacy application state. Restore selected user data only after the base system is installed and verified. Existing backups include substantial system/user backups and a separate Vorta backup; their contents and restore procedures still need explicit verification during installation preparation.

## 3. Target architecture

### Base operating system

- NixOS 26.11 stable, flake-based.
- Home Manager 26.11.
- Repository-driven configuration.
- Target host configuration: `nixosConfigurations.desktop`.
- Separate test configuration: `nixosConfigurations.audit-vm`.

### Desktop

- Niri Wayland compositor.
- Noctalia shell, pinned in the project context to version 5.6.0.
- greetd + tuigreet login.
- Wayland portals and desktop integration.
- PipeWire and WirePlumber audio stack.
- NetworkManager networking.

### Storage and boot

Target installation design:

- LUKS-encrypted root.
- ext4 root filesystem.
- EFI system partition formatted VFAT.
- systemd-boot.
- No Btrfs snapshot dependency in the target storage plan.

The exact final partition layout, device identifiers, mount configuration, and recovery procedure must be confirmed against the target hardware before installation. Do not infer disk identities from old system notes.

### Networking

- NetworkManager.
- NixOS firewall.
- OpenSnitch with a default-deny policy design.
- DNSCrypt with a signed resolver list.
- Scoped OpenSnitch permissions rather than broad DNSCrypt allowances.
- IPv4/IPv6 behaviour, DNSSEC, resolver operation, and no-plaintext-fallback behaviour require first-boot testing.

### Security and integrity

The planned security stack includes:

- AppArmor.
- OpenSnitch.
- Linux Audit (`auditd`).
- AIDE.
- Firejail for selected applications where justified.
- ClamAV as part of the security plan.
- Restricted administrative access and sudo policy.
- systemd service hardening.
- Kernel hardening.

Not every item should be treated as runtime-verified merely because it exists in a module. Verify service state, policy behaviour, permissions, and operational cost after installation.

### Applications and development

- Selective Flatpak rather than indiscriminate use.
- Rootless containers where useful.
- Project-specific development shells.
- Keep development dependencies isolated from the base system when practical.
- Preserve a minimal, maintainable base package set.

## 4. Repository and workflow

Repository path:

```text
~/src/nixos-26.11-workstation
```

Branch at the last confirmed check:

```text
review-fixes
```

Known top-level areas include:

```text
flake.nix
flake.lock
hosts/
home/
modules/
niri/
tests/audit-vm/
docs/
```

Important configuration modules include:

```text
modules/core/
modules/desktop/
modules/hardware/
modules/networking/
modules/security/
modules/services/
```

The exact current tree should always be inspected before editing; this report is an orientation document, not a replacement for the live repository.

### Git safety rules

The worktree has multiple staged, unstaged, and untracked changes. Do not assume a clean tree.

- Never reset, checkout, clean, or discard work to simplify a task.
- Never stage or commit unless explicitly asked.
- Preserve existing staged and unstaged distinctions.
- Do not delete or move VM disk artifacts.
- Inspect `git status --short` and relevant diffs before and after edits.
- Avoid broad refactors when a narrow change is sufficient.

At the last recorded status, `modules/security/auditd.nix` was `AM`: the original new module content was staged, and the new audit service ordering block was unstaged. `tests/audit-vm/vm-variant.nix` was also `AM`. The untracked `nixos-audit-vm.qcow2` artifact must be preserved. Re-check current status before any Git operation.

## 5. Current project status

### Completed or validated before 2026-12-09

The project roadmap records the following as completed:

- NixOS 26.11 flake and lockfile established.
- Home Manager 26.11 integrated.
- Niri + Noctalia architecture.
- NetworkManager networking.
- Default-deny OpenSnitch policy configured.
- DNSCrypt signed resolver list verified.
- DNSCrypt configuration check passed.
- DNSCrypt cache-seeding pre-start script evaluated.
- Broad DNSCrypt OpenSnitch permission replaced with scoped rules.
- Networking and firewall review completed.
- systemd service hardening review completed.

These are configuration/review milestones. First-boot runtime checks remain necessary.

### Completed on 2026-12-09

- Investigated Linux Audit event losses during startup.
- Identified an original ordering gap between `audit-rules-nixos.service` and `auditd.service`.
- Added explicit `Requires` and `After` relationships in the production audit module.
- Tested corrected ordering in a separate NixOS VM across two normal boots.
- Both corrected test boots showed `auditctl lost=0`, no audit loss probe hits, and no kernel `kauditd hold queue overflow` messages.
- Evaluated the production desktop configuration.
- Inspected generated auditd and audit-rules systemd units.
- Completed a dry-run build plan.
- Built the full desktop system successfully.
- Inspected the actual generated audit rules unit inside the build result.

Detailed evidence and caveats are in:

`docs/reports/AUDIT-STARTUP-ORDERING-INVESTIGATION.md`

### Still pending

- Installation media checksum verification and USB creation.
- UEFI boot and storage-layout verification.
- Backup/recovery verification.
- Fresh NixOS installation.
- First boot and essential runtime checks.
- Network and DNS validation.
- OpenSnitch GUI/default-deny validation.
- Desktop, hardware, audio, portals, sleep/wake, shutdown checks.
- AIDE database initialization on the clean installation and scheduled check verification.
- Backup schedule, retention, restore test, and LUKS recovery notes.
- Post-install security isolation refinements.
- Dynamic DNSCrypt/OpenSnitch rules (Option 4).
- Final Git review and explicit decision about staging/committing known-good changes.

## 6. Security monitoring project — required workstream

Security monitoring is a required part of the workstation architecture, not an optional afterthought.

### Intended outcome

A lightweight, local-only, rule-based monitoring and alerting layer that detects relevant security and system events, explains them, and notifies the user through the desktop.

It must not depend on cloud services, external dashboards, or AI services. It must not autonomously perform destructive remediation.

### Planned signal sources

- OpenSnitch connection events and denied outbound attempts.
- AIDE file-integrity results.
- Linux Audit events.
- journald and systemd service health.
- `ss` and system state for listening sockets and network changes.
- Authentication and sudo events.
- Changes to important system configuration, executable, and persistence locations.
- Process/application behaviour where useful and supportable.

### Areas to monitor

1. Security-service health and unexpected service failures.
2. Network anomalies and unexpected listening ports.
3. File-integrity changes in sensitive locations.
4. Authentication failures and privilege changes.
5. New or unexpected services and persistence.
6. Application behaviour and repeated denied outbound connections.
7. Monitoring health itself, including audit event loss, backlog pressure, and collector failure.

### Alert requirements

Each actionable notification should include:

- Severity: informational, warning, or critical.
- What happened.
- Relevant process, application, or service.
- Relevant file, address, or destination when available.
- Why the event was flagged.
- Suggested safe next action.

Start with informational and non-destructive alerts. Do not automatically kill processes, delete files, disable services, or change firewall policy based on untested heuristics.

### Detection discipline

Distinguish:

- **Rule-based detection:** an event matches a defined suspicious pattern.
- **Behavioural anomaly detection:** an event differs from a measured baseline.

Do not label ordinary network activity as suspicious merely because a process opened a connection. Build a baseline, tune false positives, and explain confidence and limitations.

### Implementation sequence

1. Complete the remaining systemd/security review.
2. Establish a clean baseline of services, processes, ports, and sensitive files.
3. Add targeted audit rules and event collection.
4. Implement a small local analysis/alerting service.
5. Integrate desktop notifications with Noctalia/Niri.
6. Add event history, severity, deduplication, and actionable explanations.
7. Perform controlled tests and measure false positives and resource use.
8. Add explicit monitoring-health and event-loss detection.
9. Consider Wazuh, osquery, or Suricata only if the lightweight design leaves a demonstrated gap.

## 7. Linux Audit investigation — current disposition

The original VM's historical boot contained three explicit kernel audit-loss events (`audit_lost=33`, `34`, and `35`) caused by `kauditd hold queue overflow`. They occurred shortly before auditd reported that it was listening.

The original generated systemd unit graph showed that the actual NixOS rules service was not ordered after the daemon.

The production module now includes:

```nix
systemd.services.audit-rules-nixos = {
  requires = [ "auditd.service" ];
  after = [
    "systemd-tmpfiles-setup.service"
    "auditd.service"
  ];
};
```

Two normal boots of the separate corrected-ordering test VM showed:

- audit rules loaded after auditd reported listening;
- `auditctl lost=0`;
- no `audit_log_lost` probe hits;
- no kernel `kauditd hold queue overflow` messages.

Production desktop configuration evaluation and full build succeeded. The generated unit in the built system includes:

```ini
After=systemd-tmpfiles-setup.service auditd.service
Before=sysinit.target shutdown.target
Requires=auditd.service
```

**Disposition:** build-verified, production runtime validation pending. Do not call this permanently resolved until the fresh installed system has been tested across ordinary boots and its audit status/loss counters reviewed.

Preserve the original VM disk and historical journal. The test VM and original VM are separate; do not confuse their disks or SSH ports. See the detailed investigation report for exact paths, timelines, evidence, and commands.

## 8. Validation and change-management policy

For configuration changes:

1. Inspect the relevant module and its imports.
2. Make a narrow, explainable change.
3. Inspect the diff.
4. Evaluate the affected options/units.
5. Evaluate the complete target configuration when appropriate.
6. Build the candidate.
7. Test runtime behaviour in an isolated VM when practical.
8. Record evidence, limitations, and rollback steps.
9. Activate only after explicit user approval.

Never treat evaluation or a successful build as proof of runtime behaviour.

## 9. Installation and first-boot checklist

### Before installation

- [ ] Verify NixOS ISO checksum.
- [ ] Create bootable USB.
- [ ] Confirm UEFI boot configuration.
- [ ] Confirm exact target disk identity and partition layout.
- [ ] Confirm LUKS encryption and ext4 root plan.
- [ ] Verify important backups and recovery media.
- [ ] Prepare installation and recovery notes.
- [ ] Review repository diff and ensure all required files are available to Nix.

### First boot: networking/security

- [ ] NetworkManager and DHCP.
- [ ] DNSCrypt service and selected resolvers.
- [ ] DNSSEC validation.
- [ ] No plaintext DNS fallback.
- [ ] DNSCrypt resolver-list refresh.
- [ ] OpenSnitch daemon and GUI.
- [ ] OpenSnitch default action set to Deny.
- [ ] Localhost and NTP rules.
- [ ] DHCP and essential traffic observed.
- [ ] IPv4 and IPv6 firewall behaviour.
- [ ] Network behaviour after reboot.
- [ ] auditd and audit-rules service health.
- [ ] `auditctl -s` reports expected enabled state and no unexpected loss.

### First boot: desktop/hardware

- [ ] Niri and Noctalia.
- [ ] Display resolution and refresh rate.
- [ ] Audio, microphone, PipeWire.
- [ ] Wi-Fi and Ethernet.
- [ ] Bluetooth if needed.
- [ ] Sleep, wake, shutdown.
- [ ] Fans and power behaviour.
- [ ] Portals, screen capture, file pickers.
- [ ] Fonts, themes, application appearance.

### After stabilization

- [ ] Configure BorgBackup and Vorta.
- [ ] Establish backup schedule and retention.
- [ ] Test complete file restoration.
- [ ] Document LUKS recovery.
- [ ] Test bootloader and NixOS generation recovery.
- [ ] Initialize AIDE database and verify scheduled checks.
- [ ] Review AppArmor and Firejail profiles.
- [ ] Review Flatpak and browser permissions.
- [ ] Review unnecessary services and listening sockets.
- [ ] Continue the local security monitoring implementation.

## 10. Working style and operational guardrails for future sessions

The user prefers clear, incremental instructions and explicit execution context.

- Label commands **Host** or **inside VM**.
- Host shell is Fish.
- Preferred editor is Micro.
- Do not ask for VM passwords.
- The separate test VM is SSH-key-only.
- Avoid ambiguous commands and placeholders.
- Give one logical step at a time and explain what it verifies.
- Do not leap to activation after evaluation/build.
- Do not alter BIOS virtualization settings; QEMU uses TCG.
- Never delete, resize, convert, move, or modify VM disks without explicit approval.
- Preserve staged and unstaged Git changes.
- Never stage or commit without explicit approval.
- Do not ask the user to repeat context already captured here; use the reports and live repository state.

## 11. Suggested starting prompt for a new ChatGPT conversation

Paste the following along with this report (and the audit investigation report) when starting a new conversation:

> We are continuing the NixOS 26.11 Workstation project. Read the attached `NIXOS-26.11-WORKSTATION-PROJECT-REPORT.md` and `AUDIT-STARTUP-ORDERING-INVESTIGATION.md` first. Treat them as the handoff baseline, but verify the live repository before making changes. Repository: `~/src/nixos-26.11-workstation`, branch last confirmed `review-fixes`. The candidate desktop system has passed Nix evaluation and a full build but has NOT been activated. Preserve all staged/unstaged/untracked work; never reset, stage, commit, or activate without explicit approval. Host shell is Fish and editor is Micro. Label every command Host vs inside VM. Never modify/delete VM disks. The audit startup-ordering correction is build-verified and test-VM-verified across two normal boots, but production runtime validation is pending. Continue the overall roadmap, with local-only security monitoring and event-loss detection as required workstreams. First inspect `git status --short` and the relevant current docs/modules; do not assume the repository is unchanged.

---

**Project disposition:** Pre-install configuration and validation are in progress. The candidate builds successfully, but installation, first-boot verification, monitoring implementation, and production runtime validation remain outstanding.
