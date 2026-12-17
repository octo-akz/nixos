# USB drives, phones, GUI file manager.
{ pkgs, ... }:

{
  # GVFS: MTP phones, trash, mounts. Its Samba/Avahi/GPhoto2 backends cannot be switched
  # off without rebuilding gvfs locally; they are D-Bus-activated and stay idle (no
  # avahi-daemon runs). Revisit only if the disk cost matters (docs/ASSESSMENT.md).
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.tumbler.enable = true;          # thumbnails (uses ffmpegthumbnailer)

  programs.thunar.enable = true;           # also wires up xfconf so settings persist

  environment.systemPackages = with pkgs; [
    android-tools                          # adb/fastboot (udev rules come with systemd)
    libmtp
    exfatprogs
  ];
}
