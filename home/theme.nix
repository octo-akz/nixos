# One theme across the system: Nord. GTK Nordic, Papirus-Dark icons, Nordic cursors,
# Kvantum for Qt. KNOWN ISSUE TO CHECK after install: the GTK file dialog (Firefox
# "Open file") looked misaligned with this theme earlier. If it still does, replace the
# theme block with adw-gtk3 (`pkgs.adw-gtk3`, name "adw-gtk3-dark"); see docs/INSTALL.md.
{ config, pkgs, ... }:

{
  gtk = {
    enable = true;
    theme = { name = "Nordic"; package = pkgs.nordic; };
    iconTheme = { name = "Papirus-Dark"; package = pkgs.papirus-icon-theme; };
    gtk4.theme = config.gtk.theme;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.nordic;
    name = "Nordic-cursors";
    size = 24;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Nordic";
    icon-theme = "Papirus-Dark";
    cursor-theme = "Nordic-cursors";
  };

  # Qt apps (KeePassXC, qBittorrent, Vorta, ...). Home Manager installs qt5ct/qt6ct and
  # Kvantum itself. Pick the Nord look once with `kvantummanager`.
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "kvantum";
  };
}
