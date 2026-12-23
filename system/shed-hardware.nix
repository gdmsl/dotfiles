# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  shed-hardware.nix — Hardware-specific configuration for shed              ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Placeholder until the laptop is installed. Replace the body with the output of
#
#   nixos-generate-config --show-hardware-config --root /mnt
#
# keeping `networking.hostName` and the boot loader lines. Until then it assumes
# an unencrypted root labelled "nixos" and an ESP labelled "boot", which is
# enough for the flake to evaluate.

{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "thunderbolt" "usb_storage" "sd_mod" ];
  boot.kernelModules = [ "kvm-intel" ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  zramSwap.enable = true;

  hardware.enableRedistributableFirmware = true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
