# Technical assessment

## 1. Material reviewed
| Material | Content |
|---|---|
| ChatGPT export | 69 conversations. Two matter: **#66 "NixOS Architecture Review"** (690 messages, 3-8 Dec 2026: inventory, decisions, architecture, install planning) and **#67** (the Linux Audit start-up ordering investigation). The rest are earlier general Linux history. |
| `Review.zip` | Snapshot of the workstation repo: modules, Home Manager, Niri/Noctalia config, scripts, docs, project journal, roadmap, reports. A placeholder hardware file. |
| Earlier work in this chat | Your original configuration, two consolidated drafts of mine, and the "master inventory review" file. |

Not available: the security monitor source (`monitoring/`), the VM test definitions
(`tests/audit-vm/`, referenced by the Review's `flake.nix`), the journal-cursor lab, and any real
hardware file. `nix` could not be run in my environment, so **nothing here has been built by me**.

## 2. How the project evolved
1. A GNOME-first install that accumulated GNOME/KDE residue; the goal became a lean Niri workstation.
2. An exhaustive inventory (≈300 items) was classified item by item by you (K/R/?), in two passes.
3. A modular repo (`Review`) was built and validated in VMs; Linux Audit start-up ordering was fixed with kernel-level tracing.
4. A local security monitor grew alongside (256 tests). It is now paused by decision.
5. A "fresh install, no state migration" policy replaced migration plans.

## 3. The existing architecture and what was wrong with it
Flat `modules/{core,hardware,networking,security,desktop,services}` with one host file. Sound
ideas, but:
- No rule keeps core independent of the GUI: the Review's `modules/core/base-packages.nix` contained Qt tooling, the
  clipboard helper and a text editor GUI.
- Duplicate or conflicting declarations: Nix store optimisation set twice, `stateVersion` inside
  `nix.nix`, Qt packages in both system and Home Manager, `loginDefs` still present although you
  removed it, `programs.home-manager.enable` alongside the NixOS module.
- An empty placeholder module (`systemd-hardening.nix`) imported into the build.
- Five automation scripts (preflight, validate, deploy, install, recovery) wrapping commands that fit in a document.
- Monitor documentation mixed into the production docs; the flake referenced files absent from the archive.
- An extra flake input and binary cache for Noctalia, although nixpkgs 26.11 ships the same version (5.6.0) and module.
- The consolidated inventory file was **stale** against your later answers (section 6).

## 4. Approaches compared
| Aspect | My earlier layered draft | The Review | Chosen |
|---|---|---|---|
| Structure | layers by dependency (core, desktop, services, home) | functional folders | **layers**, with the Review's security modules placed in `services/` |
| DNS | module defaults (plaintext bootstrap, Cloudflare) | strict no-plaintext design, vendored signed list, two pinned providers | **Review** (it is a stated policy; mine silently broke it) |
| OpenSnitch | package only | declarative default-deny rules + UI service | **Review** |
| Audit | absent | validated start-up ordering | **Review** |
| AIDE | 5 files | `/etc /boot /root` | **Review's scope**, with FAT-safe attributes for `/boot` |
| PipeWire idle suspend | set in PipeWire (wrong place) | WirePlumber rule | **Review** |
| `/dev/shm` | duplicate `fileSystems` entry | `specialFileSystems` + `mkAfter` | **Review** |
| Noctalia | nixpkgs module | flake input + tag + cachix | **nixpkgs** (same 5.6.0; fewer moving parts); fallback in section 8 |
| Portals | custom routing | custom routing | **none**: niri's module already does it |
| Niri config | patched original | rebuilt from yours | **Review's**, minus the EDITOR block |
| Scripts / docs | one check script | five scripts, many docs | **one script, four docs**, monitor material in `deferred/` |

## 5. Disposition of every significant component
| Disposition | Components |
|---|---|
| **Retained** | LUKS2 + ext4 + systemd-boot; stock kernel; zram; NetworkManager (Wi-Fi random MAC); PipeWire; greetd + tuigreet; strict DNS design; OpenSnitch rules; auditd ordering; ClamAV updater; Flatpak; Wireshark; firewall settings; sudo/root policy; journald limits |
| **Retained with improvements** | AIDE (FAT attributes, explicit config path, sandboxed unit); AppArmor (`killUnconfinedConfinables = false`); `/dev/shm`; WirePlumber idle rule; dnscrypt `require_dnssec/nolog/nofilter` made explicit (they were documented but missing from the settings); Obsidian without `--no-sandbox` |
| **Consolidated** | modules → four layers; Qt theming in one place; EDITOR in one place; one store-optimisation mechanism; portals via the niri module; Thunar via its NixOS module (wires xfconf) |
| **Redesigned** | directory structure and docs layout; install procedure (explicit, no wrapper script); dotfile handling (live-editable symlinks to the repo) |
| **Deferred** | sandbox overrides for NetworkManager/dnscrypt/OpenSnitch/Flatpak; Firejail; GVFS without Samba/Avahi/GPhoto2; custom audit rules; the security monitor; a secrets manager |
| **Removed** | systemd-hardening placeholder; preflight/validate/deploy/install/recovery scripts; kernel-module blacklist and coredump override (your D21/D22); `loginDefs`; Vim, `pass`, Inkscape, Audacity, kid3, 0 A.D.; custom portal routing; duplicate Qt packages; Noctalia flake input and cachix; `programs.home-manager.enable` |

## 6. Discrepancies investigated
| Conflict | Finding | Resolution |
|---|---|---|
| Master review says Vim/`pass`/Inkscape/Audacity/kid3 are KEEP | In the conversation your **last** explicit answers (second pass, msgs #194-208) are O12, O29, O30, O40, O44 = **REMOVE**; the Review's home module agrees | Removed. Last explicit answer wins |
| Master review says git-lfs REMOVE | Your final answer is O43 = **KEEP** | Kept |
| My draft used Cloudflare + module defaults | Your decision (msg ≈#380) is no plaintext DNS, two pinned providers | Review's design adopted |
| Review keeps `loginDefs` | Your decision and the inventory say remove | Removed |
| RAM 16 GB (said here) vs 32 GB (journal) | cannot be resolved from files | configuration is RAM-independent; verify with `free -h` |
| Review hardware file | placeholder with fake UUIDs | ignored; generated at install |
| Review neovim treesitter plain vs original `withAllGrammars` | the plugin sits in `home.packages`, not in Neovim's runtime path; parsers compile on demand | kept the Review's plain package; revisit with your Neovim config |
| `getty@tty2` | you chose to disable it (I had overridden this earlier) | disabled again; recovery = previous generation or installer USB |
| Noctalia `settings.toml` | it is a valid declarative name; GUI changes go to `~/.local/state/noctalia/`, so a read-only file is fine | kept, renamed `config.toml` (the documented name) |

## 7. Mistakes in my own earlier drafts (corrected here)
A plaintext-bootstrap DNS setup; the idle-suspend property in the wrong component; five apps added
that you had removed; a module blacklist you had rejected; a `// comment` that swallowed a closing
brace in a Niri binding (caught by a parser before shipping); a custom portal routing layer that
the niri module already provides.

## 8. Verification performed, and its limits
Run on this final tree, by static analysis only:
- syntax of all 44 Nix files (0 errors), all imports and `${./file}` references resolve, no duplicated option definitions, no references to removed components;
- all 100 package names exist in the nixpkgs 26.11 source, none removed or aliased to `throw`;
- every new option name checked against the 26.11 NixOS and Home Manager sources;
- all 11 Noctalia keys checked against the 5.6.0 schema; the Niri config parses and keeps 57 of your 58 binds (Mod+P removed with 0 A.D., one mic-mute key added).

**Not verified (cannot be, without running Nix):** option *type* correctness, evaluation, and the build.
That is what `./scripts/check.sh` is for. If the nixpkgs Noctalia route fails, the fallback is the
Review's: add the `noctalia` flake input (tag `v5.6.0`, cache `noctalia.cachix.org`) and
`inputs.noctalia.nixosModules.default`.

## 9. Information needed (only what blocks nothing but should be confirmed)
1. RAM: 16 or 32 GB?
2. Are `monitoring/`, `tests/audit-vm/` and `~/nixos-journal-cursor-lab` safely archived off the machine?
3. The target disk is only known at install time (`lsblk`); no value is assumed.
