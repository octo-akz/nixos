# Browsers, downloads, RSS. (Mod+F Firefox, Mod+I and Mod+E LibreWolf.)
{ pkgs, ... }:

{
  # Firefox is package only: the HM module would own profile files.
  home.packages = with pkgs; [
    firefox librewolf tor-browser
    qbittorrent
    newsboat
  ];
}
