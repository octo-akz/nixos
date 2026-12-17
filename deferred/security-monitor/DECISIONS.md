# Decisions and requirements

Source for everything below: `archive/PROJECT-JOURNAL.md` (section 7) and
`archive/WORKSTATION-ROADMAP.md`. "Decided" means it is recorded as an agreed policy or is
implemented and tested; "proposed" means it was suggested and not confirmed.

## Principles (decided)
- No cloud telemetry or external reporting.
- Preserve raw observations separately from detections.
- Deterministic, explainable rule evaluation. A detection is a rule match, not proof of compromise.
- No automatic remediation.
- Failures must be visible: never silently ignore storage or rule failures.
- Reproducible build and configuration; Python standard library only.

## Runtime and storage (implemented)
- Python >= 3.13, `src/` layout, CLI `nixos-local-security-monitor = security_monitor.service:main`.
- SQLite event store, schema v3. Idempotent insertion; reusing an event ID with different
  content is an error. Writes are serialized with `BEGIN IMMEDIATE`; event insert and
  checkpoint update commit atomically.
- Persistent audit-status checkpoints and per-component health checkpoints; health
  failure/recovery transitions carry an episode identity.

## Journal continuity policy (decided; implementation incomplete)
The central design problem: a rolling 5-minute lookback is not a durable position and can
silently lose records. The reviewed policy:
1. **Never resume from an uncertain position.** Indeterminate continuity: do not advance the
   cursor, do not set a new baseline, report unhealthy, retry.
2. **A proven-missing (vacuumed) cursor is a recorded event, not a stop.** Persist a durable
   `coverage_gap` event (old cursor, old boot ID, detection time, earliest retained entry),
   keep the old checkpoint, then start a distinct `gap_recovery_baseline` linked to the gap.
3. Gap and acknowledgement history are append-only. Target schema v4: checkpoint keyed by
   source, gap history, acknowledgement history.
4. Verify the cursor by an **inclusive** `journalctl --cursor=<stored>` lookup and require the
   first returned `__CURSOR` to equal the stored one. Empty output with exit 0 is *not*
   evidence of continuity. Fallback: `sd_journal_seek_cursor` + `sd_journal_test_cursor`.
5. `--dmesg` implicitly limits to the current boot, so every kernel-journal call must pass
   `--boot=all`. One code path, not two.
6. Bound batches in the reader (not with `journalctl -n`); commit the last fully processed
   cursor; process **every** entry, not just rule matches.
7. Persist events and the cursor in **one transaction**. A crash before commit replays; after
   commit it resumes. Collection, parsing, rule or storage failure must not advance the cursor.
8. Boot transitions: compare each entry's boot ID with the previous one; record each
   transition (`{source}:{previous_boot}:{new_boot}`) in the same transaction; mark
   `tail_unverified`; record `boot_unobserved` if `--list-boots` shows a boot with no entries.
   Treat the boot list as a hint only. A transition alone is informational.
9. Shared cursor/batch/gap/health machinery is source-agnostic; each collector supplies a
   filter and classifier. Event IDs for new sources: `nixos-audit-journal:{source}:{boot_id}:{cursor}`;
   existing v3 kernel IDs are preserved across migration.

## Implemented foundation for the policy
`journal_cursor.py`: `CursorContinuity` (`MATCH`, `CURSOR_ABSENT`, `INDETERMINATE`) and
`classify_cursor_lookup()`. `MATCH` needs a valid lookup whose first cursor equals the
stored one; any empty/failed/malformed result is `INDETERMINATE`. It does not guess *why* a
cursor is absent.

## Scope decisions
- First scope is observation of kernel/audit evidence; additional sources (`unit:<name>`) later.
- The monitor is **independent of the OS configuration**: the OS must boot, update and
  roll back identically with it absent. This is why it is deferred rather than integrated.
- Not decided: alert delivery, rule corpus beyond the production rules, resource budget.
  See `OPEN-QUESTIONS.md`.
