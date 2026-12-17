# Fonts. For Devanagari/other scripts on the web add `noto-fonts` here (large).
{ pkgs, ... }:

{
  fonts = {
    packages = with pkgs; [
      nerd-fonts.ubuntu-sans
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      roboto-serif
      font-awesome
      orbitron
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      serif = [ "Roboto Serif" ];
      sansSerif = [ "UbuntuSans Nerd Font" ];   # verify: fc-list | grep -i ubuntusans
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
