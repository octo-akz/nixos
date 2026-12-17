# Bootloader, LUKS, CPU microcode and firmware. Stock kernel (26.11: 6.18 LTS).
{ lib, ... }:

{
  boot.loader.systemd-boot = {
    enable = true;
    editor = false;                # the kernel command line cannot be edited at boot
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;         # hold a key during boot to see the menu

  # Mapper name "cryptroot" must match the install step; the UUID comes from the
  # generated hardware-configuration.nix.
  boot.initrd.luks.devices."cryptroot" = {
    bypassWorkqueues = true;       # lower latency on NVMe
    allowDiscards = true;          # TRIM through LUKS (reveals free blocks, not data)
  };

  # /boot is private (systemd-boot's random seed). Overrides the generated 0022 masks.
  fileSystems."/boot".options = lib.mkForce [ "fmask=0077" "dmask=0077" ];

  # Filesystem baseline you chose: ext4, VFAT, NTFS, exFAT (LUKS is always present).
  boot.supportedFilesystems = [ "ext4" "vfat" "ntfs" "exfat" ];

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
}
