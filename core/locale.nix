# Time, language, console keyboard.
{ pkgs, ... }:

{
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # One login TTY: tty2 is disabled (your decision). Recovery is the installer USB.
  systemd.services."getty@tty2".enable = false;

  # TTY tweak: Win key = Meta; Alt+Left/Right no longer switch virtual terminals
  # (Ctrl+Alt+F2 still does).
  systemd.services."systemd-vconsole-setup".serviceConfig.ExecStartPost =
    "${pkgs.kbd}/bin/loadkeys ${pkgs.writeText "novtswitch-override.map" ''
      alt keycode 105 = Left
      alt keycode 106 = Right
      keycode 125 = Meta_L
      keycode 126 = Meta_R
    ''}";
}
