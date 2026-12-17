# LAYER 3a: SERVICES. System-level security tooling and features: daemons, setuid
# wrappers, audit. One file each; the import line is the on/off switch.
# (The planned local security MONITOR is NOT part of this layer: see deferred/.)
{ ... }:

{
  imports = [
    ./apparmor.nix
    ./auditd.nix
    ./opensnitch.nix
    ./clamav.nix
    ./aide.nix
    ./flatpak.nix
    ./wireshark.nix
    # ./firejail.nix        # OFF on purpose: see the file
  ];
}
