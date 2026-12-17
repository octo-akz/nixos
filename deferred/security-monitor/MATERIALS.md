# Materials: what exists, where, and what is missing

## Preserved in this repository (`archive/`, unedited)
| File | Content |
|---|---|
| `PROJECT-JOURNAL.md` | Full project history; section 7 is the monitor's state and policies. |
| `WORKSTATION-ROADMAP.md` | Roadmap and phases, including the monitor's place in them. |
| `AUDIT-STARTUP-ORDERING-INVESTIGATION.md` | Evidence for the audit-rules ordering fix (already in production). |
| `NIXOS-26.11-WORKSTATION-PROJECT-REPORT.md` | Status handoff report. |
| `reports-README.md` | Index of the reports. |

## NOT in any archive this repository was built from (verify they are backed up)
| Material | Where the journal says it lives |
|---|---|
| Monitor source (`monitoring/`, 14+ modules) and its 256 tests | the workstation repository, `~/src/nixos-26.11-workstation/monitoring/` |
| VM test definitions (`tests/audit-vm/`) | same repository; the flake referenced them |
| Journal-cursor lab: exports, imported corpus, 48 per-boot journals, manifests | `~/nixos-journal-cursor-lab/` (about 27 MB export + 24 MiB corpus) |

**These live in your home directory, which a fresh install wipes.** `scripts/home-allowlist.txt`
now lists them. Before the install, create and verify one archive and keep a copy off the machine:

```
cd ~ && tar -czf monitor-materials-$(date +%F).tar.gz \
    src/nixos-26.11-workstation nixos-journal-cursor-lab
sha256sum monitor-materials-*.tar.gz > monitor-materials.sha256
tar -tzf monitor-materials-*.tar.gz | head          # confirm it lists the monitoring/ and tests/ directories
```
Recorded hashes from the journal, for the lab corpus: export
`660646f9f55bb1771790a6b79eb69eea6f2726f84f5474d4e0f77824ea2a1d1d`, imported corpus
`79697b7c7a4f957113c52583941f0497325baa11023f62add1b921f801fe38d4`.
