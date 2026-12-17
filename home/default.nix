# LAYER 3b: HOME. Everything that belongs to the user account (Home Manager).
# Rule: user apps are installed HERE, never in core/ or desktop/.
{ ... }:

{
  home.username = "akz";
  home.homeDirectory = "/home/akz";
  home.stateVersion = "26.11";       # first-install release; never change

  imports = [
    ./shell.nix                      # kitty, fish, small shell tools
    ./theme.nix                      # GTK / Qt / icons / cursor / dark mode
    ./dotfiles.nix                   # editable configs linked from this repo
    ./apps                           # everything you launch
  ];
}
