# Integration boundaries

Everything here is a **proposal for the future**, derived from what production now exposes.
Items marked *verify* were not tested.

## The rule that keeps the installation safe
The production configuration must never import or depend on the monitor. Integration is
exactly **one new file** (a future `services/security-monitor.nix`; it does not exist today) plus **one package definition**,
added only when the monitor passes its own acceptance gates. Removing that one import must
return the system to today's behaviour.

## What production provides (the monitor's data sources)
| Source | Provided by | Notes |
|---|---|---|
| Kernel + audit records | `services/auditd.nix`, journald | Audit rules ordering is validated (`archive/AUDIT-STARTUP-ORDERING-INVESTIGATION.md`). No custom audit rules are loaded yet: choosing them is part of the monitor work. |
| Journal | `core/tools.nix` (journald settings) | Capped at **500 MB / 1 month**. Gaps are therefore normal if the monitor is offline longer than that: this is why the cursor policy treats a vacuumed cursor as a recorded event. |
| File integrity | `services/aide.nix` | Weekly report is written to the journal (`aide-check.service`). Scope: `/etc`, `/boot`, `/root`. *verify* how best to ingest it. |
| Outbound connections | `services/opensnitch.nix` | Daemon decisions appear in the journal. *verify* what is machine-readable. |
| Mandatory access control | `services/apparmor.nix` | Denials arrive as kernel/audit records. |
| Malware signatures | `services/clamav.nix` | Updater only; no scan results unless scans are run. |

## Proposed shape of the service (not decided)
- A system service started **after** `auditd.service`, with its own state directory
  (`/var/lib/security-monitor`, mode 0700), no network access, read-only access to the
  journal (`systemd-journal` group) and whatever audit access is actually needed. *verify* the
  minimum set of capabilities.
- Packaged as a Python application built from the monitor's own `pyproject.toml`. Note the
  default `python3` in nixpkgs 26.11 is **3.14**, while the 256-test baseline was run on 3.13.18.
  Run the suite on both before packaging.
- Hardening profile checked with `systemd-analyze security`, applied only after the service
  has run cleanly without it.

## What must not change when integrating
- Observations stay separate from detections; no automatic remediation.
- A monitor failure must never block boot, login, updates or rollback.
- State is local and disposable: the fresh-install policy (no `/var/lib` restore) means a
  reinstall starts a new baseline, which the continuity design records as a distinct event.

## Interfaces to define later
1. How detections reach the user (nothing is decided: see `OPEN-QUESTIONS.md`).
2. Whether AIDE and OpenSnitch output are ingested as sources or left independent.
3. A stable on-disk schema version and migration path (v3 now, v4 planned).
