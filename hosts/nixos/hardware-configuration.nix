# STAND-IN for the dry run only. Replace during install with:
#   nixos-generate-config --root /mnt --show-hardware-config > hosts/nixos/hardware-configuration.nix
# The LUKS mapper in it must be named "cryptroot" (see core/boot.nix).
{ lib, ... }: {
  nixpkgs.hostPlatform = "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault true;

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usb_storage" "sd_mod" ];
  boot.kernelModules = [ "kvm-intel" ];

  boot.initrd.luks.devices."cryptroot".device = "/dev/disk/by-uuid/00000000-0000-0000-0000-000000000001";

  fileSystems."/" = {
    device = "/dev/mapper/cryptroot";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/0000-0001";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };
}
