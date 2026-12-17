# Fresh installation: NixOS 26.11

**This wipes the target disk.** Nothing here is run for you. Every command that destroys data
uses a variable you must set yourself after reading `lsblk`.

## 0. Facts used, and what is deliberately not assumed
- Hardware recorded in the project journal: Intel i7-9700, ASUS PRIME B365M-A, Intel UHD 630.
  The configuration enables Intel VA-API decode (`desktop/graphics.nix`) on that basis.
- **RAM: the journal says 32 GB, you told me 16 GB.** Nothing depends on it (`/tmp` is capped at
  50% of RAM, zram at 25%). Check `free -h` after install and tell me if the record is wrong.
- **The disk is not assumed.** The hardware file in the earlier archive was a placeholder with
  fake UUIDs; the real one is generated during install.
- VT-x is currently disabled in the BIOS. It is not needed for the install.

## 1. Before you touch the disk
1. **Verified backups** of everything listed in `scripts/home-allowlist.txt`. Test a restore of one file.
2. **Archive the security-monitor materials** (they are not reproducible; see
   `deferred/security-monitor/MATERIALS.md`) and keep a copy off this machine.
3. Decide where the **LUKS recovery record** (passphrase hint, header backup) will live.
4. A USB stick with the **minimal NixOS 26.11 ISO** (check its SHA-256 against the download page).
5. BIOS: boot in **UEFI** mode; **Secure Boot off** (systemd-boot is unsigned here).
6. Validate this repo **on the running system** first (it needs no install):
   ```
   cd ~/nixos && nix flake lock
   nixos-generate-config --show-hardware-config > hosts/nixos/hardware-configuration.nix   # stand-in only
   git add -A && ./scripts/check.sh        # must pass: package names, evaluation, build, size
   ```
   Commit `flake.lock`. Replace the stand-in hardware file during install (step 3).

## 2. Partition, encrypt, format (live ISO, bash)
```
lsblk -f                                  # identify the disk by size and model; do not guess
DISK=/dev/CHANGE-ME                       # e.g. /dev/nvme0n1 or /dev/sda
case $DISK in *nvme*|*mmcblk*) P=${DISK}p ;; *) P=$DISK ;; esac

sgdisk --zap-all $DISK                                            # DESTROYS everything on $DISK
sgdisk -n1:0:+1G -t1:ef00 -c1:ESP -n2:0:0 -t2:8309 -c2:cryptroot $DISK
mkfs.fat -F32 -n ESP ${P}1
cryptsetup luksFormat --type luks2 ${P}2
cryptsetup open --allow-discards ${P}2 cryptroot                  # the name must stay "cryptroot"
mkfs.ext4 -L nixos /dev/mapper/cryptroot
mount /dev/mapper/cryptroot /mnt
mkdir /mnt/boot && mount -o umask=0077 ${P}1 /mnt/boot
cryptsetup luksHeaderBackup ${P}2 --header-backup-file /tmp/luks-header.img   # copy it to removable media NOW
```
Layout is intentionally simple: ESP + one LUKS container with ext4. No Btrfs and no snapshots
(your decision): recovery relies on NixOS generations, Git and backups.

## 3. Install
Copy this repo to the live system as `~/nixos` (USB), including `flake.lock`. Then:
```
cd ~/nixos && (git init -b main 2>/dev/null || true)            # nix-shell -p git, if git is missing
nixos-generate-config --root /mnt --show-hardware-config > hosts/nixos/hardware-configuration.nix
grep -nE 'cryptroot|fsType|updateMicrocode' hosts/nixos/hardware-configuration.nix   # sanity: ext4, vfat, mapper "cryptroot"
git add -A
nixos-install --flake .#nixos --no-root-passwd
nixos-enter --root /mnt -c 'passwd akz'
mkdir -p /mnt/home/akz && cp -r ~/nixos /mnt/home/akz/nixos
nixos-enter --root /mnt -c 'chown -R akz:users /home/akz'
```
Do **not** run `check.sh` on the live ISO: its store is in RAM. The build happens on the disk
inside `nixos-install`. Reboot, remove the USB.

## 4. First boot: validate (in this order)
| # | Check | Expect |
|---|---|---|
| 1 | tuigreet appears, login works, Niri starts | your keybindings work (`Mod+Shift+/` shows them) |
| 2 | `systemctl --user status noctalia` | active; Noctalia's setup wizard runs once |
| 3 | `systemctl --failed` and `journalctl -p 3 -b` | nothing unexpected |
| 4 | `getent hosts example.org` and `ss -lntup | grep ':53'` | resolves; only 127.0.0.1 / ::1 listening |
| 5 | OpenSnitch UI prompts | allow your browsers and nix once; the rules for DNS/NTP are preloaded |
| 6 | `sudo auditctl -s`, `systemctl status auditd audit-rules-nixos` | audit enabled, units active |
| 7 | `sudo aa-status` | AppArmor loaded |
| 8 | `systemctl list-timers` | `aide-check`, `clamav-freshclam`, `nix-gc`, `fstrim` present |
| 9 | `sudo aide --config /etc/aide.conf --init && sudo mv /var/lib/aide/aide.db.new /var/lib/aide/aide.db` | baseline created |
| 10 | `flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo` | remote added |
| 11 | Firefox: File ▸ Open, and a screen-share test | dialog correct and readable; sharing works |
| 12 | `fc-list \| grep -i ubuntusans`, `vainfo`, `pw-top` | font family present; VA-API profiles; audio nodes |
| 13 | `free -h`, `sudo cryptsetup status cryptroot`, `sudo fstrim -v /` | RAM matches expectation; `discards` shown; TRIM works |
| 14 | Wi-Fi connects | (captive portals will not work: see SECURITY.md) |
| 15 | `noctalia msg --help` | confirm `session lock` (Mod+L) and `panel-toggle launcher` exist |

If the GTK file dialog (check 11) looks misaligned, switch the theme block in `home/theme.nix`
to `pkgs.adw-gtk3` / `"adw-gtk3-dark"` and run `nrs`; `desktop/integration.nix` already provides
the icon fallback.

## 5. Restore your data
Restore **only** the paths in `scripts/home-allowlist.txt` (never a blanket copy, never `/var/lib`):
```
rsync -aHAX --files-from=scripts/home-allowlist.txt /path/to/backup/ ~/
```
Then restore the security-monitor materials separately if you want to keep developing them.

## 6. Recovery and troubleshooting
| Symptom | Action |
|---|---|
| New generation misbehaves | choose the previous entry in the boot menu (hold a key at boot); `nrs` after fixing |
| No login screen / greetd fails | boot the previous generation. `tty2` is disabled by design, so the other recovery path is the installer USB |
| Cannot unlock or boot at all | installer USB: `cryptsetup open <part> cryptroot`, mount, `nixos-enter --root /mnt`, fix, `nixos-rebuild boot --flake ~/nixos#nixos`. If the header is damaged: `cryptsetup luksHeaderRestore` from your backup |
| No network / DNS dead | `journalctl -u dnscrypt-proxy`; check OpenSnitch is not blocking its rule; as a last resort stop `opensnitchd` temporarily. Plain resolvers are intentionally absent: re-enable one only as a conscious, temporary exception |
| OpenSnitch locked everything | the UI must be running (`services.opensnitch-ui`); `systemctl stop opensnitchd` while you fix the rule, then start it |
| AIDE reports many changes | expected after a rebuild; review, then update the baseline (see `services/aide.nix`) |
| Build error after an update | `nix flake lock --update-input nixpkgs` is not needed: restore the previous `flake.lock` from Git |

## 7. Maintenance
`nup` weekly; read the AIDE report; `nix-collect-garbage` is automatic (generations older than 30 days).
26.11 is supported until the end of its cycle (~6 months); plan the 27.05 upgrade by changing the two
branch names in `flake.nix` and reading the release notes first.
