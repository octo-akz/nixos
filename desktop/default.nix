# LAYER 2: DESKTOP. The graphical session as one replaceable unit (assumes core).
# Compositor, shell, login, portals, audio, graphics, fonts, removable storage.
# No user apps here (those live in home/apps).
{ ... }:

{
  imports = [
    ./niri.nix
    ./noctalia.nix
    ./login.nix
    ./integration.nix
    ./audio.nix
    ./graphics.nix
    ./fonts.nix
    ./storage.nix
  ];
}
