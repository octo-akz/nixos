# Terminal, shell, and everyday shell integrations.
{ pkgs, ... }:

let
  flake = "~/nixos#nixos";
in
{
  # Hand-tuned apps are installed as packages only (no programs.<app> module), so Home
  # Manager never writes or shadows their config. Home Manager still writes
  # ~/.config/fish/config.fish and ~/.config/git/config.

  programs.fish = {
    enable = true;
    interactiveShellInit = "set -g fish_greeting";
    shellAbbrs = {
      nrb = "~/nixos/scripts/config-guard.sh preview";      # build + show which apps changed version
      nrt = "sudo nixos-rebuild test --flake ${flake}";     # run it, no boot entry
      nrs = "~/nixos/scripts/config-guard.sh switch";       # snapshot, switch, report config drift
      nup = "nix flake update --flake ~/nixos";
    };
  };

  programs.zoxide.enable = true;
  programs.fzf.enable = true;
  programs.nix-search-tv = {
    enable = true;
    enableTelevisionIntegration = true;
  };
  programs.television.enable = true;

  # What programs.yazi.enable used to add: `y` changes directory on exit.
  programs.fish.functions.y.body = ''
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if read -z cwd < "$tmp"; and test "$cwd" != "$PWD"; and test -d "$cwd"
      builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
  '';

  home.packages = [
    pkgs.kitty
    pkgs.btop
    (pkgs.writeShellApplication {            # `ns <query>`: search nixpkgs
      name = "ns";
      runtimeInputs = with pkgs; [ nix-search-tv fzf ];
      text = ''exec nix-search-tv "$@"'';
    })
  ];
}
