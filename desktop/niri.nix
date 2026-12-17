# The compositor. The nixpkgs module already wires portals, gnome-keyring and the
# systemd units; useNautilus = false sends file dialogs to the GTK portal instead.
{ pkgs, ... }:

{
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  services.xserver.xkb.layout = "us";      # session keyboard layout (no Xorg is installed)

  environment.systemPackages = with pkgs; [
    xwayland-satellite                     # X11 apps, only when needed
    wl-clipboard
  ];
}
