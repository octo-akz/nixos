# Noctalia v5: bar, launcher, notifications, lock screen. Packaged and wrapped by
# nixpkgs 26.11 itself (5.6.0), so there is no extra flake input or binary cache.
# Its systemd user service is the ONE owner of startup: niri's config must not
# spawn it as well.
{ ... }:

{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # recommendedServices (bluetooth, upower, power profiles) left OFF: desktop PC.
  };
}
