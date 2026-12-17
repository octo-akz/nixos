# Wireshark GUI with capture privileges for members of the "wireshark" group.
{ pkgs, ... }:

{
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
  users.users.akz.extraGroups = [ "wireshark" ];
}
