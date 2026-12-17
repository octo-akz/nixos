# Video, music (mpd + rmpc), Spotify.
{ config, pkgs, ... }:

{
  # mpv is package only: config, watch_later and scripts are yours (mpris is baked in below).

  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    extraConfig = ''
      audio_output {
        type "pipewire"
        name "PipeWire"
      }
    '';
  };

  home.packages = with pkgs; [
    (mpv.override { scripts = [ mpvScripts.mpris ]; })
    rmpc mpd-mpris playerctl               # playerctl = the media keys
    cava
    spotify
    feh
  ];
}
