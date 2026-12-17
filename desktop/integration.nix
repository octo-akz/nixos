# Plumbing between apps and the session.
{ pkgs, ... }:

{
  # niri's module registers the GNOME portal (screen sharing, screenshots); the GTK
  # portal is needed for file dialogs, notifications and access prompts.
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  programs.dconf.enable = true;            # lets home-manager set GTK settings
  security.polkit.enable = true;           # Noctalia ships an optional agent

  environment.systemPackages = [ pkgs.adwaita-icon-theme ];  # symbolic-icon fallback
}
