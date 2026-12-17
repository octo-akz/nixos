# Disk and memory behaviour.
{ ... }:

{
  fileSystems."/".options = [ "noatime" ];
  services.fstrim.enable = true;           # pairs with allowDiscards in boot.nix

  boot.tmp = {
    useTmpfs = true;                       # /tmp in RAM
    tmpfsSize = "50%";                     # a cap, not a reservation
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;                 # sane with zram
    "vm.page-cluster" = 0;
    "vm.vfs_cache_pressure" = 50;
  };
}
