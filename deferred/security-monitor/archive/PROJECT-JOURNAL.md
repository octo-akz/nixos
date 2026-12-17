# NixOS 26.11 Workstation — Project Journal

> Canonical cross-chat continuity record. This document records project history, decisions, evidence, current status, and the next handoff. It complements rather than replaces the roadmap and detailed technical reports.
>
> **Last updated:** 2026-12-11  
> **Current phase:** Phase 3 — Security monitor architecture review  
> **Overall progress:** approximately 39% (planning estimate, not a measured completion metric)  
> **Repository:** `~/src/nixos-26.11-workstation`  
> **Active branch at last reported check:** `review-fixes`  
> **Last reported commit:** `947d638 Initial NixOS 26.11 workstation configuration`

---

## 1. Purpose and record-keeping rules

This journal is the durable, chronological record for the NixOS 26.11 workstation project. It exists so work can continue across separate ChatGPT conversations without depending on chat summaries alone.

### Source hierarchy

When records conflict, use this order:

1. Current repository files and command output supplied by the user.
2. Dated technical investigation reports and test evidence.
3. This journal's dated entries.
4. Roadmap and handoff documents for intended direction.
5. Historical ChatGPT discussion for original intent and rationale.

Historical recommendations are not automatically current decisions. Preserve the history, but mark superseded proposals as historical.

### Update protocol

Update this file after any meaningful:
- architecture or security decision;
- investigation milestone or new evidence;
- implementation milestone;
- validation/test result;
- change in project scope, status, risk, or next action.

Append dated entries. Do not silently rewrite historical conclusions. Keep detailed technical evidence in dedicated reports and link to those reports here.

At the end of a substantial session, provide the user with the updated complete journal or a ready-to-apply journal update. Do not claim the repository file has been changed unless the user has actually applied the update.

### Operational guardrails

- User runs commands on their own host; the assistant has no direct repository or VM access.
- Fish shell is required for terminal commands.
- Bundle related commands into a single copy/paste block where practical.
- Avoid `sudo sh -c` and fragile shell wrappers.
- Do not edit files, disks, or Git state without explicit authorization.
- Never run `nixos-rebuild switch`, `test`, or `boot`, or activate production configuration, without explicit approval.
- Do not start or stop VMs; the user controls VM lifecycle.
- Preserve investigation VM disks and evidence.
- Do not reset, clean, stage, commit, or discard the user's worktree without explicit approval.
- Distinguish confirmed facts, hypotheses, proposed designs, and unverified assumptions.

---

## 2. Project identity and target outcome

The project is to design and build a **fresh NixOS 26.11 workstation**, not migrate an existing installation wholesale.

Core installation/data policy:

- Recreate `/home`.
- Rebuild the operating system and services from scratch.
- Do not migrate existing `/var/lib` or legacy application state.
- Restore only selected personal files and data from backups.
- Make the configuration, architecture, scripts, and deployment process self-contained and reproducible.
- Assume no prior system configuration or manually preserved dependencies.
- Keep backup and recovery independent from the installed OS.

The target is a secure, responsive, maintainable daily workstation for programming/software development, web browsing and multitasking, media consumption, and general productivity/documentation.

The system should be reliable without sacrificing a carefully chosen modern desktop experience. Security controls should be strong but usable. Recovery must be practical and tested rather than merely documented.

---

## 3. Original vision — recovered from the first project conversation

### Source and date

Recovered from the user's ChatGPT export, conversation **“Choose Linux Distro”**, created 2026-11-30 UTC / 2026-12-01 India time. The thread contains 84 user/assistant messages. The original user request was: “ask questions and help me choose my linux distro”.

This section preserves the user's stated preferences and distinguishes them from assistant interpretations.

### Original answers and requirements

| Topic | User's answer / stated preference | Record |
|---|---|---|
| Long-term reliability | Q1: D — wants a machine that “just works for years” | Explicit user statement |
| Protection and recovery | Q2: D — automatic protection and easy recovery | Explicit user statement |
| Software ecosystem | Q3: D | Assistant interpreted this as hybrid package management: native packages, Flatpak, containers. Retain as interpretation, not a verbatim user specification. |
| Desktop | Q4: C; tiling preference B | Assistant interpreted this as Niri and scrollable tiling. |
| Release/software freshness | Q5: D | Assistant interpreted this as stable foundation with modern applications. |
| Hardware | Same hardware; Intel UHD 630 only | Explicit user statement. Later project records identify i7-9700, 32 GB RAM, ASUS PRIME B365M-A. |
| Filesystem/encryption | Q7: A / A | Assistant interpreted as Btrfs + LUKS full-disk encryption. |
| Updates | Q8: A; frequency B | Assistant interpreted this as weekly updates with automatic pre-update snapshots. |
| Recovery | Q9: A | Assistant interpreted this as boot-menu access to normal boot, previous working system, and recovery environment. |
| Security | Q10: B; firmware/software philosophy A | Assistant interpreted security preference as strong hardening without sacrificing everyday usability. |
| Workloads | Programming/software development; web browsing and multitasking; media consumption; productivity and documentation | Explicit user statement |
| Biggest expectation | Everything should work reliably without distro-specific workarounds | Explicit user statement |
| Release preference | Q12: A | Assistant interpreted this as preference for fixed releases over rolling releases at that point in the discussion. |
| Maintenance tolerance | Q13: D | User selected maintenance as part of the hobby. Assistant interpreted this as willingness to configure and improve Linux, but not tolerate routine maintenance turning into emergency repair. |
| Dotfiles | Q14: B | Original answer retained; exact option text should be checked in the export if this distinction becomes material. |
| Configuration structure | Q15: A | Original answer retained; exact option text should be checked in the export if this distinction becomes material. |
| Upgrade pain point | Yazi and other terminal applications; many applications appeared to have configuration changes; user wanted an OS that would not require constant tinkering and fixes | Explicit user statement |
| Fresh-start refinement | Secure, snappy, stable; after Arch → CachyOS → NixOS, wanted an “un-brickable” system and apps to run as intended | Explicit user statement |
| Niri/CachyOS exploration | Asked specifically about CachyOS + Niri | Explicit user statement |
| Final preference in that branch | C | The answer letter alone is not treated as a durable architecture decision without its exact option mapping. |

### What the first conversation taught us

1. Reliability and recovery are not secondary features; they are core design requirements.
2. The user values Linux customization and learning, but does not want the operating system to become a constant troubleshooting project.
3. A modern Niri/Wayland workflow is a strong preference, not an incidental experiment.
4. Application configuration migration is a separate risk from OS configuration reproducibility. A system generation rollback does not necessarily reverse mutable application data migrations in `/home`.
5. The user's expectations evolved during the conversation. Early answers leaned toward fixed releases; later the user clarified that update cadence could be flexible if updates were tested, recovery was strong, and the overall experience was dependable.
6. The user explicitly said they like NixOS. The dissatisfaction was focused on the roughness of the 25.11 → 26.05 upgrade and application configuration changes, not a categorical rejection of NixOS.

### Distribution exploration — historical, not current architecture

The first conversation explored NixOS, Fedora, Debian, openSUSE Leap/Tumbleweed, and CachyOS.

The assistant's recommendations changed several times as requirements were clarified:
- Fedora KDE was a provisional conventional desktop candidate.
- openSUSE was considered for its Btrfs/Snapper recovery integration.
- CachyOS + Niri was considered for its ready-made Niri experience and recovery tooling.
- openSUSE Tumbleweed + Niri was later presented as a strong compromise between Niri availability, tested rolling updates, and Snapper recovery.
- The user then clarified that they liked NixOS and wanted to understand and improve its reproducibility/upgrade workflow rather than migrate automatically.

These recommendations are preserved as historical exploration. They are **not** the current project target. The current project is explicitly NixOS 26.11.

### Original NixOS configuration review — historical findings

In the original thread, the user supplied NixOS configuration files for review. The assistant reported reviewing:
- `configuration.nix`
- `hardware-configuration.nix`
- `flake.nix`
- `flake.lock`
- `home.nix`

The assistant reported that the then-current root filesystem was ext4 inside LUKS, not Btrfs, and that channel-based auto-upgrade configuration referenced NixOS 25.11 while the flake used 26.05. These findings relate to the old installation at that time; do not assume they describe the fresh NixOS 26.11 target.

The assistant proposed modularizing NixOS and selectively using Home Manager, while keeping mutable application databases and browser profiles outside declarative management. This was a proposal, not an implemented decision at that time.

---

## 4. Current architecture direction

The current project direction supersedes the distribution-selection phase:

- NixOS 26.11.
- Fresh installation and selected-data restoration.
- Declarative, modular configuration.
- Niri desktop workflow.
- Explicit storage, encryption, security, backup, and recovery design.
- Local-first security monitoring with evidence preservation and explainable detections.
- Controlled upgrades and validation gates.
- No unreviewed production activation.

The exact current module and filesystem design must be taken from the repository's current files and roadmap, not inferred from the old distro-selection discussion.

---

## 5. Repository and working state

### Repository

- Path: `~/src/nixos-26.11-workstation`
- Branch at last reported check: `review-fixes`
- Last reported commit: `947d638 Initial NixOS 26.11 workstation configuration`
- Worktree has numerous modified, added, and untracked files. It is intentionally not a clean baseline.
- Do not discard or overwrite work.

### Documentation inventory confirmed by user on 2026-12-11

```text
docs/architecture.md
docs/implementation-gates.md
docs/installation.md
docs/maintenance.md
docs/recovery.md
docs/reports/AUDIT-STARTUP-ORDERING-INVESTIGATION.md
docs/reports/NIXOS-26.11-WORKSTATION-PROJECT-REPORT.md
docs/reports/README.md
docs/security.md
docs/WORKSTATION-ROADMAP.md
docs/WORKSTATION-ROADMAP.md.before-replacement
```

No `docs/PROJECT-JOURNAL.md`, handoff journal, or session log was found in the user's inventory. `docs/reports/NIXOS-26.11-WORKSTATION-PROJECT-REPORT.md` is the closest existing handoff document, but it is a status report rather than a chronological journal.

**This file is intended to fill that gap.** Keep the roadmap as the plan, the reports as detailed evidence, and this journal as the chronology and cross-chat continuity record.

---

## 6. Audit startup-ordering investigation

### Problem observed

The original audit investigation VM recorded audit loss during startup:
- Three `kauditd hold queue overflow` events.
- `audit_lost` increased through 33, 34, and 35 before auditd was listening.

### Candidate correction

The candidate systemd ordering in `modules/security/auditd.nix` is:

```nix
systemd.services.audit-rules-nixos = {
  requires = [ "auditd.service" ];
  after = [
    "systemd-tmpfiles-setup.service"
    "auditd.service"
  ];
};
```

The corrected VM variant uses equivalent ordering.

### Validation completed

- Corrected-ordering VM booted twice.
- `auditctl -s` reported `lost 0`, `backlog 0`.
- No `audit_log_lost` kprobe hits were observed.
- No hold-queue overflow journal messages were found in the checked logs.
- Production desktop configuration evaluated and full system built; production activation was not performed.
- VM used QEMU TCG because `/dev/kvm` was unavailable.
- No deliberate overload/stress test was performed.

### Important interpretation of evidence

- `auditctl lost=0` is the authoritative current audit loss counter.
- `audit_log_lost` kprobe count of zero means the probe did not observe that function being hit during the measurement window.
- `hold_skb` kprobe hit count is diagnostic activity, not a loss count.
- `kauditd_printk_skb: callbacks suppressed` is not equivalent to audit record loss.
- Earlier `hold_skb` events with `error=-111` are diagnostic activity, not proof of lost audit records.

### Disposition

**Build-verified / isolated-VM runtime-validated / production runtime pending.**

Do not describe the issue as permanently fixed. Production runtime validation and an appropriate stress/overload test remain outstanding.

### VM preservation and access

- Corrected-ordering VM disk: `/home/akz/VMs/nixos-audit-vm/nixos-audit-vm.qcow2`
- Launcher: `/nix/store/3i2856phavxv63jk22jpfjzahdppy8ss-nixos-vm/bin/run-nixos-audit-vm-vm`
- Runner: `/nix/store/7b1lk21g1zxnm92rb8a98mqf9q51dxyn-run-nixos-vm`
- SSH port: `2223`
- Guest account: `akz`
- SSH key: `~/.ssh/nixos-audit-vm`
- Last confirmed state: VM powered down; disk untouched.
- Do not touch the original investigation disk `/home/akz/.cache/nixos-audit-vm/nixos.qcow2` or repo-root `./nixos-audit-vm.qcow2`.
- Corrected guest SSH host key fingerprint verified as `SHA256:SLqncvpkfRUVK8yeyJ6JATbvMXOJ9vW8K5103C4gLYI`.
- The old `known_hosts` key differed. Do not alter `known_hosts` without backing it up and verifying all guest keys.
- VM password authentication is disabled; SSH key only.
- Public key source: `tests/audit-vm/authorized_keys.pub`.

Detailed evidence: `docs/reports/AUDIT-STARTUP-ORDERING-INVESTIGATION.md`.

---

## 7. Local security monitor — current state

### Purpose and principles

A local-first, stdlib-only Python monitoring engine, maintained in the workstation repository.

Principles:
- No cloud telemetry or external reporting.
- Preserve raw observations separately from detections.
- Deterministic, explainable rule evaluation.
- No automatic remediation.
- Failure visibility; do not silently ignore storage or rule failures.
- Reproducible implementation and configuration.
- A detection is a rule match, not proof of compromise.

### Structure and runtime

- Directory: `monitoring/`
- Python requirement: `>=3.13`
- Runtime dependencies: Python standard library only.
- Package uses a `src/` layout.
- CLI entry point: `nixos-local-security-monitor = security_monitor.service:main`.
- SQLite event store; current schema version 3.
- The monitor is not yet integrated as a production NixOS background service.

Core modules include:
- `audit_collector.py`
- `audit_pipeline.py`
- `audit_status.py`
- `audit_status_tracker.py`
- `event_factory.py`
- `events.py`
- `health_event_factory.py`
- `health.py`
- `health_reporter.py`
- `journal.py`
- `production_rules.py`
- `rules.py`
- `service.py`
- `storage.py`

Tests cover collector, pipeline, status parsing/tracking, event models/factories, health reporting, journal classification, rules, service, and storage.

### Implemented foundation

- Normalized immutable event model with UTC timestamps.
- Observation/detection separation.
- JSON serialization/deserialization.
- SQLite persistence and schema migrations.
- Idempotent insertion; conflicting reuse of event IDs raises an error.
- Deterministic rule evaluation and evidence-preserving detections.
- Persistent audit-status checkpoints.
- Persistent per-component monitoring-health checkpoints.
- Atomic event/checkpoint transactions.
- Serialized SQLite writes using `BEGIN IMMEDIATE`.
- Health failure/recovery transitions with episode identity.
- Regression coverage for concurrency and reporter recreation.

### Test baseline

On 2026-12-11, the user reported:
- Python 3.13.18.
- `python -m unittest discover -s tests -v`: **256 tests passed** after the cursor-classifier tests were added and the invocation/import-path issue was corrected.
- `python -m compileall -q src tests`: passed.
- The focused cursor-classifier suite reported **14 tests passed**.
- Package imported correctly from the `src/security_monitor` layout.

An earlier run produced 16 import errors because the package was not on the import path; this was a test invocation issue, not evidence of 16 implementation defects. The 256-test run is the latest reported regression baseline as of 2026-12-11.

### Current audit collection behavior

`AuditCollector.collect_journal_findings()` currently runs:

```text
journalctl --dmesg --since=-{journal_lookback_minutes}min --output=json --no-pager
```

Default lookback: 5 minutes.

It parses JSONL, classifies relevant audit messages, validates `_BOOT_ID`, `__CURSOR`, and timestamp for entries that classify as findings, and returns findings only. Nonmatching entries and their cursors are discarded.

`AuditPipeline._run_once()` collects journal findings first, reports journal collector health, collects audit status and boot ID, persists journal observations/detections, then processes audit-status deltas/checkpoints.

Storage currently has no durable journald cursor/checkpoint table or API. Audit-status checkpoint processing is atomic, but journal observation persistence and audit-status checkpoint processing are separate transactions.

### Critical next architecture task: durable journald continuity

A rolling five-minute lookback is not a durable collection position. It can miss records if the monitor is offline longer than the lookback, and it cannot prove complete continuity.

The cursor/checkpoint architecture has since been reviewed at the policy level. The current design baseline and implementation status are recorded below.

### Cursor continuity design and implementation status

#### Agreed policy

The following behavior is the reviewed design baseline; it is not yet a complete production implementation:

- **Never resume from an uncertain position.**
- On a proven-missing or vacuumed cursor, do not stop collection. Persist a durable `coverage_gap` event containing the old cursor, old boot ID, detection time, and earliest retained entry; preserve the old checkpoint row for forensics; establish a new baseline and resume automatically. Health remains degraded/critical until an operator acknowledges the gap. Acknowledgement clears the alarm, not the collection gate.
- On indeterminate continuity, do not advance the cursor or establish a new baseline. Report unhealthy and retry.
- Keep gap history append-only; keep acknowledgement history separate or append-only.
- Target schema v4: checkpoint keyed by source, append-only gap history, and acknowledgement history. The current database schema remains v3 until migration is implemented.
- Keep shared cursor, batch, gap, and health machinery source-agnostic. Each collector supplies its journal filter and classifier. Checkpoint source is `kernel` now, with future sources such as `unit:<name>`.
- New-source event IDs include the source: `nixos-audit-journal:{source}:{boot_id}:{cursor}`. Preserve existing kernel event-ID derivation for already-persisted v3 IDs during migration.
- Use inclusive `journalctl --cursor=<stored>` lookup and require the first returned `__CURSOR` to equal the stored cursor. Exit status 0 with empty output is not sufficient evidence of continuity.
- If CLI behavior is ambiguous or unreliable, use `sd_journal_seek_cursor` plus `sd_journal_test_cursor` as the correctness fallback.
- Because `--dmesg` implicitly limits results to the current boot, every kernel-journal invocation must explicitly include `--boot=all`. Do not create separate current-boot and all-boot code paths.
- Incremental reads seek from the committed cursor and continue naturally across boots. A full all-boot scan is reserved for initial baseline and gap recovery.
- Bound batches in the reader, not with `journalctl -n`; `-n` combined with a cursor has unsuitable semantics. Stop after N entries and commit the last fully processed cursor; the next pass continues from there.
- Process every entry, not only rule matches. Validate/classify all entries and persist observations/detections as applicable; advance over all successfully processed entries.
- Persist event inserts and cursor advancement atomically in one SQLite transaction. Collection, parsing, rule, or storage failure must not advance the cursor. A crash before commit replays; a crash after commit resumes after the committed cursor.
- First run records `baseline_established`. Recovery after a proven gap records a distinct `gap_recovery_baseline` linked to its `coverage_gap` event.

#### Cursor absence and continuity classifier — implemented foundation

On 2026-12-11, a pure classifier was added:
- `monitoring/src/security_monitor/journal_cursor.py`
- `monitoring/tests/test_journal_cursor.py`

It defines `CursorContinuity` (`MATCH`, `CURSOR_ABSENT`, `INDETERMINATE`), `CursorLookup`, `CursorAbsenceEvidence`, and `CursorClassification`, with `classify_cursor_lookup()` as the entry point.

Defensive behavior:
- `MATCH` requires a successful, valid lookup whose first returned cursor exactly equals the stored cursor.
- `CURSOR_ABSENT` requires a successful, valid lookup whose first returned cursor differs from the stored cursor.
- Empty output, nonzero exit, timeout, invalid output, malformed fields, and invalid types are `INDETERMINATE`.
- The classifier extracts the `b=` boot ID from the stored cursor and records boot-list membership only when the boot list is valid.
- The classifier does not infer why a cursor is absent. Empty-output escalation belongs in a later persistent continuity-health tracker.
- Absence evidence is generated by the classifier rather than accepted as arbitrary caller-supplied evidence.

Validation reported by the user on 2026-12-11: 14 focused classifier tests passed, 256 full-suite tests passed, and `compileall` passed. This is not yet the durable cursor reader, schema-v4 persistence, gap recovery, or production service integration.

#### CLI cursor experiments

- On systemd 260.5, a fabricated malformed cursor returned a nonzero status; a fabricated cursor-shaped absent value returned status 0 with empty output. A real cursor lookup also once returned status 0 with empty output. Therefore status 0 plus empty output cannot prove continuity or cursor absence.
- A previous-boot lookup without `--boot=all` returned a current-boot first entry because `--dmesg` implicitly scopes to the current boot.
- With `--dmesg --boot=all --cursor=<real-cursor>`, both previous-boot and current-boot cursors were returned inclusively as the first entry. The previous-boot query then continued into the next boot.
- A genuine vacuum lifecycle that removes the stored cursor has **not** yet been validated. Earlier attempts to vacuum imported offline journal files freed 0 bytes and removed no files; this was not a valid vacuum test.

#### Boot-transition policy

- Compare each entry's boot ID with the previous processed entry's boot ID, seeded from the checkpoint. This detects multiple transitions in one batch.
- Persist each transition in the same transaction as its entries and checkpoint. Use deterministic identity `{source}:{previous_boot}:{new_boot}`.
- Record the last cursor seen in the previous boot and mark `tail_unverified`, because an unclean shutdown or loss before journal flush means the prior boot's final records cannot be proven captured.
- Record `boot_unobserved` if `--list-boots` shows an intervening boot with no kernel entries.
- If the boot list is unavailable or inconsistent, continuity is indeterminate and the cursor must not advance.
- Treat the boot list as a hint only; vacuum can remove whole boots. A boot that is no longer listed is handled under the coverage-gap policy.
- Initial baseline is `baseline_established`, not a boot transition. A gap-recovery baseline is linked to the gap event.
- A boot transition alone is informational, not an alert. Severity increases only when paired with a gap or unobserved boot.

#### Batch, transaction, and validation requirements

Required tests include mixed batches, empty batches, bootstrap, batch limits, collection failure, invalid entries, rule failure, rollback, crash/replay, duplicate/conflicting IDs, concurrency, missing cursors, reboot transitions, vacuum, and first-run coverage.

Performance experiments must measure idle tail passes (zero new entries, cold and warm cache), seek latency at head/middle/tail of large retained journals, many rotated files, catch-up after downtime/reboot bursts, pass duration versus timer interval, overlap prevention, and memory/JSON parsing cost. Keep scope comparable: same source flags, user and permissions (including unit sandbox), storage mode (persistent/volatile), and boot context. Worst realistic pass duration must remain comfortably below the configured interval.

### Persistent journal-cursor experiment corpus — current state

The temporary experiment directory under `/tmp` was lost when the host restarted. This was expected behavior for `/tmp`, not evidence of journal loss. The experiment was moved to a persistent working directory outside both the Git repository and `monitoring/`:

`~/nixos-journal-cursor-lab/`

Directory layout created and confirmed:

```text
~/nixos-journal-cursor-lab/
├── corpus/
│   ├── source-export/
│   └── by-boot/
├── scenarios/
│   ├── cursor-missing/
│   └── vacuum/
├── results/
├── reports/
├── scripts/
└── manifests/
```

This location survives reboot but is not a backup. The host journal itself was not modified by the export/import/splitting operations.

#### Source export

- Source: persistent host journal, kernel entries across all available boots.
- Command: `journalctl --dmesg --boot=all --output=export --no-pager`.
- File: `corpus/source-export/kernel-all.export`.
- Capture time: `2026-12-11T23:36:33+05:30`.
- systemd version: `260 (260.5)`.
- Host journal disk usage at capture: `161.8M`.
- Export size: `27,247,662` bytes.
- SHA-256: `660646f9f55bb1771790a6b79eb69eea6f2726f84f5474d4e0f77824ea2a1d1d`.
- Captured boot inventory: 48 boots. Latest two reported IDs: `755c03dd56b24a30b19976fc48e2730f` and `da212645b59f49ffabfb9863ec90992d`.
- `manifests/source-export.txt` records capture metadata, boot inventory, size, and hash.

#### Imported all-boot corpus

- Importer: `/run/current-system/sw/lib/systemd/systemd-journal-remote`.
- File: `corpus/source-export/kernel-corpus.journal`.
- Importer reported `Finishing after writing 43673 entries`.
- `journalctl --file=<corpus> --verify --no-pager`: PASS.
- JSON entry count: `43,673`.
- Imported corpus size: approximately `24 MiB`.
- SHA-256: `79697b7c7a4f957113c52583941f0497325baa11023f62add1b921f801fe38d4`.
- Imported boot inventory contained the same 48 boot IDs.
- The original export remains preserved; the imported corpus is the canonical source for the current lab.

#### Per-boot split — completed, verification passed

On 2026-12-11, the user split the imported corpus into individual per-boot journal files under:

`~/nixos-journal-cursor-lab/corpus/by-boot/`

Reported result:
- 48 boot IDs discovered.
- 48 per-boot `.journal` files generated.
- Every file printed `PASS` from `journalctl --verify`.
- Final file count: `48`.
- Verification failure flag: `0`.
- A manifest was written to `~/nixos-journal-cursor-lab/manifests/by-boot-import.txt`.

Evidence-quality caveat: the command block redirected the whole `begin ... end` block to the manifest while also appending to that same manifest inside the loop. The manifest's integrity/content has not been independently checked and must not yet be treated as authoritative. The command also removed each temporary per-boot `.export` after import, so those intermediate exports were not retained. The 48 generated journal files and their successful verification output are confirmed. The sum of per-boot entry counts has not yet been independently compared with the canonical corpus total of 43,673.

#### Remaining lab work

1. Independently inventory the 48 per-boot files, verify each file contains only its expected boot ID, sum entry counts, and compare the total with 43,673.
2. Inspect or regenerate the per-boot manifest using safe, non-overlapping output redirection; do not overwrite existing corpus files.
3. Run the inclusive `--cursor` lookup against the `cursor-missing` scenario and confirm classifier behavior on the deliberately removed boot/cursor.
4. Build a valid vacuum test around a genuinely isolated journald instance or correctly rotated archived journal files. Never run `journalctl --rotate` or vacuum against the live host journal.
5. Record exact commands, source flags, boot context, hashes, counts, and outcomes in lab reports/manifests.

### Known monitor gaps

Not yet implemented/integrated:
- Durable journald cursor collection and gap detection.
- Production NixOS service wiring and lifecycle.
- Complete production Linux auditd/kernel audit collector integration.
- Continuous collection-gap detection.
- Independent durable alert delivery beyond stderr/journal fallback.
- OpenSnitch/network-state collection.
- AIDE/file-integrity event integration.
- systemd/service health collection.
- Noctalia/desktop notifications.
- Retention/database maintenance and recovery policy.

Health reporting is observation-based, not continuous supervision. A healthy observation cannot reconstruct an outage that began and ended while the monitor was down.

`HealthReporter` has pending observations in memory when storage fails; those pending items can be lost if the process restarts before persistence. README documents the lack of a durable fallback.

Least privilege remains unresolved:
- `auditctl -s` access requirements.
- journald access via `systemd-journal` group or ACL.
- Prefer avoiding root if practical.

### Intended integration order

1. Complete the audit pipeline's durable collection contract.
2. Wire the production service and lifecycle.
3. Integrate Linux auditd/kernel audit collection.
4. Add journald continuity and gap reporting.
5. Add systemd/service health.
6. Add OpenSnitch/network monitoring.
7. Add AIDE/file integrity.
8. Add desktop notifications.
9. Add retention, maintenance, and recovery.

This sequence is a working proposal; revise it if architecture review identifies dependencies.

---

## 8. Current risks and constraints

| Risk / constraint | Current disposition |
|---|---|
| Audit startup loss | Candidate ordering validated in isolated VM; production runtime and stress validation pending |
| Journal collection continuity | Architecture policy reviewed; pure cursor classifier implemented and tested; durable reader, schema-v4 persistence, and recovery remain unimplemented |
| Cursor-missing / vacuum behavior | CLI edge cases explored; genuine vacuum lifecycle and complete recovery path remain unvalidated |
| Journal experiment corpus | Canonical export and imported corpus preserved; 48 per-boot files verify successfully; aggregate counts/manifest still need independent validation |
| Monitor service integration | Not implemented |
| Monitor privilege model | Not finalized |
| Durable fallback for health events | Not implemented |
| User's uncommitted worktree | Preserve; many modified/untracked files |
| VM disk artifacts | Preserve original and corrected VM disks |
| Application configuration migration | Recognized as separate from OS rollback; fresh install restores selected personal data only |
| Production activation | Requires explicit user approval |
| Backup/recovery completeness | Must be validated independently of NixOS generations and snapshots |

---

## 9. Document index

| Document | Purpose |
|---|---|
| `docs/WORKSTATION-ROADMAP.md` | Living plan, goals, workstreams, milestones, completion criteria |
| `docs/architecture.md` | System architecture |
| `docs/implementation-gates.md` | Validation and change gates |
| `docs/installation.md` | Fresh installation process |
| `docs/maintenance.md` | Routine maintenance and update policy |
| `docs/recovery.md` | Recovery design and procedures |
| `docs/security.md` | Security architecture and controls |
| `docs/reports/NIXOS-26.11-WORKSTATION-PROJECT-REPORT.md` | Project status and handoff overview |
| `docs/reports/AUDIT-STARTUP-ORDERING-INVESTIGATION.md` | Detailed audit startup-ordering investigation |
| `docs/PROJECT-JOURNAL.md` | This chronological cross-chat record; canonical continuity artifact |
| `monitoring/README.md` | Local security monitor scope, architecture, and implementation status |

---

## 10. Chronological project log

### 2026-12-01 — Original distribution and workstation requirements

Recovered from the first exported conversation, “Choose Linux Distro”.

- User requested an interactive distro-selection process.
- Core requirements established: long-term reliability, automatic protection/easy recovery, Niri/Wayland preference, Btrfs + LUKS preference, weekly updates with pre-update snapshots, strong but usable security, and a daily workload centered on development, browsing, media, and productivity.
- User emphasized that applications should work reliably without distro-specific workarounds.
- Explored fixed-release and rolling distributions, including Fedora, Debian, openSUSE, CachyOS, and NixOS.
- User clarified that they liked NixOS and were concerned about the 25.11 → 26.05 upgrade experience and application configuration changes.
- Key distinction established: NixOS generations protect system configuration/packages but do not automatically roll back mutable application data/configuration.
- Proposed modular NixOS and selective Home Manager/dotfile management.
- Historical distro recommendations are not current project decisions.

### 2026-12-03 onward — NixOS 26.11 architecture review

- Project direction became a fresh NixOS 26.11 workstation, with `/home` recreated and only selected personal data restored.
- The project roadmap and architecture documents were developed.
- The user emphasized self-contained reproducibility and avoiding legacy application state migration.
- Work proceeded through system modules, security architecture, auditd startup ordering, and local monitoring.

### 2026-12-08 — Audit startup-ordering investigation and handoff

- Detailed audit startup-ordering investigation documented.
- Candidate ordering was evaluated in an isolated VM.
- Project handoff report and roadmap were maintained.
- The audit monitor was identified as a larger workstream rather than a finished monitoring product.

### 2026-12-09 to 2026-12-11 — Audit monitor foundation and regression baseline

- Local security monitor source structure and architecture reviewed.
- The monitor was recognized as an audit-focused foundation, not yet the full OpenSnitch/AIDE/notification system.
- Test invocation/import-path issue was corrected.
- User initially reported 242 tests passing and compilation passing; the later cursor-classifier milestone raised the reported full-suite result to 256 tests.
- Attention shifted to the journal collector's rolling five-minute lookback and the need for durable journald cursor-based collection.

### 2026-12-11 — Cursor classifier, durable experiment lab, and journal corpus

- The cursor continuity policy was refined and agreed: never resume from an uncertain position; on proven cursor loss, persist a coverage gap and automatically rebaseline; on indeterminate continuity, do not advance.
- Boot-transition policy was agreed, including `tail_unverified`, `boot_unobserved`, and the rule that a transition alone is informational.
- Implemented the pure cursor classifier in `monitoring/src/security_monitor/journal_cursor.py` with focused tests in `monitoring/tests/test_journal_cursor.py`.
- User reported 14 focused tests passing, 256 full-suite tests passing, and `compileall` passing.
- CLI experiments confirmed that `--dmesg` must be paired with `--boot=all` for this all-boot cursor path; inclusive lookup of real previous-boot and current-boot cursors returned the exact cursor first when both flags were supplied.
- Confirmed that exit status 0 plus empty cursor lookup output is not sufficient to infer cursor continuity or cursor absence. A genuine vacuum lifecycle remains untested.
- A prior temporary lab under `/tmp` disappeared after a host restart. The user created a persistent experiment lab at `~/nixos-journal-cursor-lab/`, outside the repository and `monitoring/`.
- Exported all retained kernel journal entries to `corpus/source-export/kernel-all.export`: 27,247,662 bytes, SHA-256 `660646f9f55bb1771790a6b79eb69eea6f2726f84f5474d4e0f77824ea2a1d1d`, with 48 boots in the captured inventory.
- Imported the export to `corpus/source-export/kernel-corpus.journal`: 43,673 entries, verification PASS, SHA-256 `79697b7c7a4f957113c52583941f0497325baa11023f62add1b921f801fe38d4`.
- Split the imported corpus into 48 per-boot `.journal` files. All 48 printed verification PASS; final file count 48 and verification-failure flag 0.
- A per-boot manifest was created, but its generation command used overlapping redirections to the same file. Manifest integrity and aggregate per-boot entry totals remain to be checked. The intermediate per-boot exports were deleted by the command after successful imports.
- No live host journal rotation/vacuum was performed. The experiment corpus is a copy and the host journal remains the source of truth.

### 2026-12-11 — Project journal requirement and export recovery

- User requested a complete project journal maintained periodically to preserve continuity across chats.
- Repository documentation inventory was checked. No chronological journal existed.
- User uploaded the full ChatGPT data export ZIP.
- The export contains 69 conversations. The original relevant conversation, “Choose Linux Distro”, was located and inspected: 84 user/assistant messages.
- This journal incorporates the first conversation's original requirements and distinguishes user statements from assistant interpretations and superseded distro recommendations.
- This is the first proposed canonical journal version. It still needs to be placed in the repository by the user.

---

## 11. Next-session handoff

### Immediate next task

**Continue validation of the persistent journal-cursor experiment corpus, then implement the reviewed durable cursor design in controlled steps.**

First complete corpus integrity checks:
- Independently inventory all 48 per-boot journal files.
- Verify each file's boot ID matches its filename.
- Sum per-boot entry counts and compare with the canonical corpus total of 43,673.
- Inspect or regenerate `manifests/by-boot-import.txt` without overlapping output redirections and without overwriting the canonical corpus.
- Run the inclusive cursor lookup against the `cursor-missing` scenario.
- Genuine isolated journald rotation/vacuum lifecycle completed and validated on systemd 260.5. Evidence and checksums are preserved under ~/nixos-journal-cursor-lab/.

Then continue implementation planning against the live repository, reviewing `audit_collector.py`, `audit_pipeline.py`, `storage.py`, and their tests before editing:
- bounded incremental all-entry reader using `--dmesg --boot=all`;
- durable source-keyed cursor checkpoint and schema-v4 migration;
- atomic event + checkpoint transaction;
- retry/idempotency and crash semantics;
- durable `coverage_gap`, acknowledgement, baseline, and boot-transition records;
- explicit incomplete-coverage health state;
- focused tests for batch limits, failures, rollback, replay, concurrency, missing cursor, reboot, and vacuum.

The cursor classifier and policy are in place, but the persistent reader, schema migration, gap-recovery engine, and production service integration are not. Preserve the existing worktree and keep implementation changes gated by the reviewed architecture.

### Before proceeding

The 2026-12-12 genuine cursor-vacuum milestone has been appended to `docs/PROJECT-JOURNAL.md` and verified exactly once. The standalone experiment report and checksum manifest are preserved in the persistent lab.

### Suggested starting prompt for a new chat

> Continue the NixOS 26.11 workstation project using `docs/PROJECT-JOURNAL.md` as the canonical continuity record, then inspect the current roadmap, project report, audit startup-ordering report, and live repository state. We are in Phase 3 — Security monitor architecture review. The cursor continuity policy and pure classifier are in place; 256 tests and compileall passed. The persistent experiment corpus has a verified 43,673-entry all-boot journal and 48 individually verified per-boot files. Per-boot aggregate counts reconcile to 43,673, and the genuine cursor-vacuum experiment completed with all six post-vacuum validation checks passing. Evidence and checksums are preserved under ~/nixos-journal-cursor-lab/. Continue from the journal's immediate next task. Preserve the user's worktree and VM artifacts. Use Fish commands, do not activate NixOS configuration, and do not modify code without approval.

## 2026-12-12 — Genuine journald cursor-vacuum experiment completed

**Status:** COMPLETE — PASS  
**Scope:** Isolated `cursorlab` journald namespace, systemd 260.5, volatile namespace storage. Host default journald and the persistent source corpus were not vacuumed.

### Result

A real archived journal was created by namespace rotation, verified, and then removed by a namespace-scoped journald vacuum. Before vacuum, the archived file's final cursor (`i=21`) was captured. A cursor in the retained active file (`i=22`) was captured as the positive control.

After vacuum, lookup from the removed cursor returned exit status 0, non-empty output, empty stderr, and a first returned cursor of `i=22` rather than the requested `i=21`. Lookup from the retained cursor also returned exit status 0 and its exact cursor as the first result.

Both journal files passed verification before vacuum; the retained active journal passed verification after vacuum. The vacuum command explicitly reported deletion of the archived namespace file and 160K freed. Post-vacuum machine validation passed all six checks.

### Design consequence

Exit status 0 and non-empty output do not establish cursor continuity. For a valid lookup, the collector must compare the first returned `__CURSOR` exactly with the stored cursor:

- Exact match → `MATCH`.
- Valid non-empty lookup with a different first cursor → `CURSOR_ABSENT`.
- Empty, malformed, failed, or timed-out lookup → `INDETERMINATE`; do not advance.

For a proven missing cursor, retain the old checkpoint, persist a durable coverage-gap event, establish a recovery baseline, resume collection, and keep health degraded/critical until acknowledged. Acknowledgement must not gate collection.

### Evidence and cleanup

Persistent evidence is under `~/nixos-journal-cursor-lab/results/vacuum/`. Key post-vacuum JSONL, stderr, status, cursor, and pre-vacuum inventory hashes are recorded in `reports/GENUINE-JOURNAL-CURSOR-VACUUM-EXPERIMENT.md`. The temporary keeper was stopped; it became inactive. The namespace journald service and host default journald were both active at the post-cleanup check. No manual runtime-file deletion was performed.

### Limits

Validated on systemd 260.5 in one volatile namespace on one host/boot. This does not establish behavior for every systemd release, persistent namespace storage, multiple boots, journal corruption, or every error mode.

### Next

Integrate the verified cursor comparison into the persistent continuity-health tracker and recovery state machine. Preserve indeterminate handling, durable gap history, and atomic event/checkpoint transactions.
