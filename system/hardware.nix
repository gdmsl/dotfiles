# Host config for yara (ThinkPad E14): boot loader, disk encryption, filesystems,
# swap, and what only this laptop has. The hardware part comes from
# `nixos-generate-config`.
{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  networking.hostName = "yara";

  # ── Boot loader ─────────────────────────────────────────────────────────
  # UEFI-only, which is fine for a fixed machine. The portable SSD uses GRUB
  # instead, since it has to boot on hardware it hasn't seen.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10; # keeps /boot from filling up
  boot.loader.efi.canTouchEfiVariables = true;

  # The NVMe disk, USB and the dock.
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-amd" ];
  # Run aarch64 binaries through QEMU, so this laptop can build and deploy the
  # homelab's Raspberry Pis.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # ── Disk encryption ─────────────────────────────────────────────────────
  boot.initrd.luks.devices."luks-d970544f-bfd2-4e62-9f87-395e7d1bc246".device =
    "/dev/disk/by-uuid/d970544f-bfd2-4e62-9f87-395e7d1bc246";

  fileSystems."/" = {
    device = "/dev/mapper/luks-d970544f-bfd2-4e62-9f87-395e7d1bc246";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/E5A9-16C5";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  # ── Swap ────────────────────────────────────────────────────────────────
  # Encrypted too, or hibernating would write memory contents to disk in the
  # clear. resumeDevice is where the kernel looks for the hibernation image.
  boot.initrd.luks.devices."luks-88d3d5fd-fdfc-4b31-9ea6-b993af4e8b7f".device =
    "/dev/disk/by-uuid/88d3d5fd-fdfc-4b31-9ea6-b993af4e8b7f";
  boot.resumeDevice = "/dev/mapper/luks-88d3d5fd-fdfc-4b31-9ea6-b993af4e8b7f";

  swapDevices = [
    { device = "/dev/mapper/luks-88d3d5fd-fdfc-4b31-9ea6-b993af4e8b7f"; }
  ];

  # ── Firmware & CPU ──────────────────────────────────────────────────────
  hardware.enableRedistributableFirmware = true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # ── Fingerprint reader (Goodix 27c6:659a) ───────────────────────────────
  # Enroll a finger once with `fprintd-enroll`, check it with `fprintd-verify`.
  #
  # Turning this on also enables fingerprint auth for every PAM service, sudo
  # and the login screen included, because their fprintAuth option defaults to
  # this one. The prompt is sequential: touch the sensor first, then fall
  # through to the password if it fails. hyprlock is the exception, see
  # default.nix.
  services.fprintd.enable = true;

  # Local LLM inference.
  services.ollama.enable = true;

  # Picks defaults for stateful services. Leave it at the release this was
  # installed with.
  system.stateVersion = "24.11";
}
