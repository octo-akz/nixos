# Everything you launch: one file per group. The import line is the on/off switch.
{ ... }:

{
  imports = [
    ./cli.nix            # terminal utilities
    ./editors.nix        # neovim, mousepad (micro is in core)
    ./files.nix          # yazi
    ./media.nix          # mpv, mpd + rmpc, Spotify
    ./internet.nix       # Firefox, LibreWolf, Tor Browser, qBittorrent, RSS
    ./office.nix         # LibreOffice, Obsidian, PDF viewer
    ./privacy.nix        # KeePassXC, Borg + Vorta, OpenSnitch UI
    ./dev.nix            # toolchains, language servers, git, direnv
  ];
}
