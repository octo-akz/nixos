# PipeWire.
{ ... }:

{
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Never suspend idle ALSA nodes (avoids pops on resume). This is a WirePlumber
  # node property, so it is set here and not in PipeWire's own context.
  services.pipewire.wireplumber.extraConfig."51-disable-suspend" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          { "node.name" = "~alsa_input.*"; }
          { "node.name" = "~alsa_output.*"; }
        ];
        actions."update-props"."session.suspend-timeout-seconds" = 0;
      }
    ];
  };
  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0
    options snd_hda_intel power_save_controller=N
  '';
}
