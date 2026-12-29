# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  shed-hardware.nix — Hardware-specific configuration for shed              ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Boot loader, disk encryption, filesystems, swap and the kernel modules this
# laptop needs, from `nixos-generate-config`. The UUIDs identify this machine's
# partitions and change if it's reinstalled.

{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "thunderbolt" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ];
  boot.kernelModules = [ "kvm-intel" ];

  boot.initrd.luks.devices."luks-f336995d-c474-47fa-a699-7fed46f85cdb".device =
    "/dev/disk/by-uuid/f336995d-c474-47fa-a699-7fed46f85cdb";

  fileSystems."/" = {
    device = "/dev/mapper/luks-f336995d-c474-47fa-a699-7fed46f85cdb";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/85A7-5535";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  # nixos-generate-config leaves this one out: it only lists the LUKS devices
  # behind filesystems, not swap.
  boot.initrd.luks.devices."luks-57f96077-df76-4401-84b2-9ade67535459".device =
    "/dev/disk/by-uuid/57f96077-df76-4401-84b2-9ade67535459";

  swapDevices = [
    { device = "/dev/mapper/luks-57f96077-df76-4401-84b2-9ade67535459"; }
  ];

  zramSwap.enable = true;

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
