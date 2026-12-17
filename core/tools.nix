# Base CLI for a headless recovery, plus trimmed NixOS defaults.
{ lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git curl wget rsync
    micro                                  # the editor
    gnupg git-crypt
    usbutils pciutils ethtool dmidecode
    nmap iftop lynis
    shared-mime-info glib
  ];
  environment.sessionVariables = {         # PAM env: reaches the TTY and the greetd session
    EDITOR = "micro";
    VISUAL = "micro";
  };

  environment.defaultPackages = lib.mkForce [ ];   # no perl/strace/rsync defaults
  programs.nano.enable = false;
  programs.command-not-found.enable = false;       # needs a nix-index database; useless with flakes

  services.dbus.implementation = "broker";

  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    SystemMaxFileSize = "50M";
    MaxRetentionSec = "1month";
    MaxFileSec = "1week";
  };
}
