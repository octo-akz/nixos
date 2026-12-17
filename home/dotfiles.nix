# Configs you edit live, versioned in this repo. Each is a symlink to the file in
# ~/nixos/home/dotfiles/, so an edit applies instantly and is also in git.
# To add one: put the file under home/dotfiles/ and add a line below.
{ config, ... }:

let
  link = path:
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/nixos/home/dotfiles/${path}";
in
{
  xdg.configFile."niri/config.kdl".source = link "niri/config.kdl";

  # Noctalia reads every ~/.config/noctalia/*.toml as declarative config; what you change
  # in its settings window is stored separately under ~/.local/state/noctalia/.
  xdg.configFile."noctalia/config.toml".source = link "noctalia/config.toml";

  # Migrate yours the same way (copy into home/dotfiles/ first), e.g.:
  # xdg.configFile."nvim".source = link "nvim";
  # xdg.configFile."kitty/kitty.conf".source = link "kitty/kitty.conf";
}
