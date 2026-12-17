# Nix itself.
{ ... }:

{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    allowed-users = [ "root" "@wheel" ];
    trusted-users = [ "root" ];
    warn-dirty = false;
  };
  nix.optimise.automatic = true;           # weekly dedupe (cheaper than auto-optimise-store)
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nixpkgs.config.allowUnfree = true;       # spotify, obsidian, unrar, firmware

  # No system.autoUpgrade: updates are deliberate (README: daily workflow).
}
