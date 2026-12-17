# ClamAV: daily signature updates, no resident daemon. Scan on demand:
#   clamscan -r ~/Downloads        (or the clamtk GUI)
{ pkgs, ... }:

{
  services.clamav = {
    daemon.enable = false;
    updater = {
      enable = true;
      interval = "daily";
    };
  };
  environment.systemPackages = with pkgs; [ clamav clamtk ];
}
