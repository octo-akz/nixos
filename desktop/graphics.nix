# GPU: Intel iGPU with VA-API hardware video decode.
# If this machine uses another GPU, replace intel-media-driver accordingly.
{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ];
  };
  environment.systemPackages = [ pkgs.libva-utils ];   # `vainfo` to verify decode
}
