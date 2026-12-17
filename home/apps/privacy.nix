# Credentials, backups, and the OpenSnitch prompt UI (the daemon is in services/opensnitch.nix).
{ pkgs, ... }:

{
  services.opensnitch-ui.enable = true;

  home.packages = with pkgs; [
    keepassxc
    borgbackup vorta
  ];
}
