# HOST: the table of contents. Which layers does this machine use?
# Hardware quirks belong here (and only here).
{ inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix        # generated at install; never hand-edit

    ../../core                          # layer 1: stands alone, headless-valid
    ../../desktop                       # layer 2: Niri + Noctalia session
    ../../services                      # layer 3a: system-level features (import = switch)

    inputs.home-manager.nixosModules.home-manager   # layer 3b: user space
  ];

  networking.hostName = "nixos";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # No backupFileExtension on purpose: an existing unmanaged file that Home Manager
    # wants to own makes activation FAIL instead of being silently renamed.
    users.akz = import ../../home;
  };

  # Records the release this machine was FIRST installed with. Never change it.
  system.stateVersion = "26.11";
}
