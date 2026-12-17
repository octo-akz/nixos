# Documents and notes.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    libreoffice
    obsidian
    zathura
    font-manager
  ];
}
