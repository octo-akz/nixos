# Deferred project: local desktop security monitor

**Status: paused by decision (2026-12). Not part of the installation. Nothing in this
repository depends on it.** Estimated remaining effort: 5-6 months.

## What it is
A local-first, stdlib-only Python (>=3.13) monitoring engine for this one workstation. It
would read kernel/audit records and journald, keep **observations** separate from
**detections**, evaluate deterministic rules, and store everything in SQLite. It never
reports to a cloud service and never remediates automatically.

## Where it stood when paused
- Core engine implemented with **256 passing tests** (reported 2026-12-11, Python 3.13.18):
  immutable event model, SQLite store (schema v3) with idempotent inserts, audit-status
  checkpoints, health tracking, rule evaluation, journal classification.
- A pure journal-cursor continuity classifier (14 tests) was added the same day.
- **Not built yet:** the durable journald cursor reader, schema v4 (checkpoints, gap and
  acknowledgement history), gap-recovery baselines, and the NixOS service packaging.

## What this repository already provides for it
Production keeps only the parts that are valuable on their own, none of which need the
monitor: Linux Audit with the validated startup ordering (`services/auditd.nix`), AIDE
(`services/aide.nix`), OpenSnitch (`services/opensnitch.nix`), AppArmor, and a persistent
bounded journal. These are the future monitor's data sources.

## Read in this order
1. `DECISIONS.md`: requirements and architectural decisions (separated from speculation).
2. `INTEGRATION.md`: where it would attach to this system, and what must not change.
3. `OPEN-QUESTIONS.md`: unresolved items and the work still to do.
4. `MATERIALS.md`: what exists, where it is, and what is **missing from this archive**.
5. `archive/`: the unedited project journal, roadmap and investigation reports.

> **Before wiping the disk:** the source tree (`monitoring/`, `tests/`) and the journal-cursor
> lab corpus are not in the archives this repository was built from. See `MATERIALS.md`.
