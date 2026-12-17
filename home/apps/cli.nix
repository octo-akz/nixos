# Terminal utilities.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    fastfetch duf ncdu iotop
    ripgrep fd tmux
    trash-cli unrar chafa
    ttyper gtypist
  ];
}
