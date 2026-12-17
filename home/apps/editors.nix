# Editors. micro (the default) is a system package in core/tools.nix; Vim is removed.
{ pkgs, ... }:

{
  # Package only: ~/.config/nvim is yours. EDITOR is micro, set once in core/tools.nix.
  home.packages = with pkgs; [
    neovim
    mousepad
    # Treesitter parsers are built on demand (gcc is installed); add grammars here once
    # the language set is settled.
    vimPlugins.nvim-treesitter
  ];
}
