# LAYER 1: CORE. Do not disturb.
# Contract: core alone builds a bootable, secure, networked, updatable, HEADLESS
# machine. Nothing here mentions a GUI or an app. Test: comment out every other
# layer in hosts/nixos/default.nix; it must still build and boot to a TTY.
{ ... }:

{
  imports = [
    ./boot.nix
    ./nix.nix
    ./users.nix
    ./locale.nix
    ./performance.nix
    ./network.nix
    ./hardening.nix
    ./tools.nix
  ];
}
