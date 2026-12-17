# nixos

NixOS 26.11 stable, Niri + Noctalia 5.6, LUKS + ext4, stock kernel, greetd login. Two flake
inputs: nixpkgs and home-manager. Built for one machine, a fresh install.

```
nixos/
├── flake.nix                      inputs + one host, no logic
├── hosts/nixos/                   which layers this machine uses; hardware lives here only
├── core/            LAYER 1       DO NOT DISTURB. Boots, logs in, networks, updates. Headless-valid.
│   boot nix users locale performance network hardening tools   (+ dnscrypt/ vendored signed resolver list)
├── desktop/         LAYER 2       the graphical session as one unit
│   niri noctalia login integration audio graphics fonts storage
├── services/        LAYER 3a      system-level security tooling; import line = on/off
│   apparmor auditd opensnitch clamav aide flatpak wireshark   (firejail: present, off)
├── home/            LAYER 3b      everything user-level (Home Manager)
│   shell theme dotfiles + apps/{cli,editors,files,media,internet,office,privacy,dev}
│   dotfiles/{niri/config.kdl, noctalia/config.toml}   live-editable, symlinked into ~/.config
├── scripts/                       check.sh (validate + build), check-pkgs.nix, home-allowlist.txt
├── docs/                          ASSESSMENT.md  SECURITY.md  INSTALL.md
└── deferred/security-monitor/     the paused monitor project: design, decisions, archive (not built)
```

## Rules
1. **Dependencies point one way:** `hosts → core, desktop, services, home`. Core knows nothing of the rest.
2. **Core stands alone:** comment out the other layers in the host file and it must still build and boot to a TTY.
3. **Imports are the switches.** No custom options. One file per concern; one file per app group.
4. **One owner per setting.** Noctalia starts only from its systemd service; EDITOR only in core; Qt theming only in home/theme.nix; DNS policy only in core/network.nix (its OpenSnitch rules in services/opensnitch.nix mirror it).
5. **Apps live in `home/apps`,** never in core or desktop.
6. **Hardware quirks only in `hosts/nixos/`.** `stateVersion` is set once and never touched.
7. **Nothing experimental in production.** The security monitor stays under `deferred/`; no module imports it.

Where does a new thing go? Needed for a headless boot → `core/`. Part of the graphical session →
`desktop/`. System daemon, audit or setuid wrapper → `services/`. Something you launch → `home/apps/`.
A config you edit by hand → `home/dotfiles/`.

## Start here
1. `docs/ASSESSMENT.md`: what was reviewed, what changed and why, what was reconciled.
2. `docs/INSTALL.md`: prerequisites, install, validation, recovery.
3. `docs/SECURITY.md`: the security model, secrets, and what is deliberately deferred.

## Daily workflow
`nup` (update inputs) → `nrb` (build) → `nrt` (try; a reboot undoes it) → `nrs` (permanent) → commit `flake.lock`.
A bad generation: choose the previous one in the boot menu. The repo must live at `~/nixos`.
