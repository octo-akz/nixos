# Open questions and remaining work

Tags: **[journal]** recorded in the project journal; **[review]** added during this review.

## Engineering still to build
1. **[journal]** Durable journald cursor reader (inclusive lookup, `--boot=all`, bounded
   batches, per-entry processing) on top of the existing classifier.
2. **[journal]** Schema v4 migration: checkpoint keyed by source, append-only gap history,
   acknowledgement history; preserve existing v3 event IDs.
3. **[journal]** Gap recovery: `coverage_gap` event plus linked `gap_recovery_baseline`.
4. **[journal]** Boot-transition recording (`tail_unverified`, `boot_unobserved`).
5. **[journal]** Persistent continuity-health tracker, including escalation of repeated empty output.
6. **[journal]** Performance experiments: idle tail passes (cold/warm), seek latency at head,
   middle and tail of large journals, many rotated files, catch-up after downtime.

## Validation gaps
7. **[journal]** A genuine vacuum lifecycle that removes the stored cursor has **not** been
   validated; earlier attempts vacuumed imported offline files and freed 0 bytes.
8. **[journal]** The per-boot corpus manifest was written with overlapping redirections;
   its integrity is unproven. Re-inventory the 48 files and reconcile against 43,673 entries.
9. **[review]** Hardware-virtualisation (VT-x) is disabled in the BIOS, so VM tests run under
   slow emulation. Decide whether to enable it for the test lab.

## Design decisions not yet taken
10. **[review]** Alert delivery: journal only, desktop notification, or something else.
11. **[review]** Rule corpus, severities and false-positive policy beyond the current production rules.
12. **[review]** Audit rule set to load (none today).
13. **[review]** Database growth and pruning, given a 1-month journal.
14. **[review]** Tamper resistance: who may write the database, and how a compromised
    account is distinguished from the monitor's own failure.
15. **[review]** Python version: validate on 3.13 and the 3.14 that nixpkgs 26.11 ships.
16. **[review]** Whether AIDE and OpenSnitch become monitor sources.
17. **[review]** Continuity across a reinstall: accept a new baseline, or export/import state.
