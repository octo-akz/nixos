# Flatpak runtime, for sandboxed GUI apps. Add the remote once:
#   flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
{ ... }:

{
  services.flatpak.enable = true;
}
