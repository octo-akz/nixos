# Login: greetd + tuigreet, no display manager and no Xorg.
{ pkgs, ... }:

{
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
      user = "greeter";
    };
  };

  # Unlock the keyring (Secret Service: Spotify, Obsidian, browsers) at login.
  security.pam.services.greetd.enableGnomeKeyring = true;
}
