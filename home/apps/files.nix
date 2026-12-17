# File management. (Thunar is a system module: desktop/storage.nix.)
{ pkgs, ... }:

{
  # Package only: ~/.config/yazi is yours. The `y` wrapper is a fish function in shell.nix.
  home.packages = [ pkgs.yazi pkgs.ffmpegthumbnailer ];   # thumbnails: yazi and Thunar
}
