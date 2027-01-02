# System config shared by every host. The flake pairs it with a host file, which
# sets the hostname, disks, boot loader and stateVersion:
#
#   yara  → ./hardware.nix                    (ThinkPad E14, AMD)
#   nomad → ./nomad.nix + ./disko-nomad.nix   (portable SSD)
#   shed  → ./shed.nix + ./shed-hardware.nix  (always-on agent box)
{
  pkgs,
  lib,
  inputs,
  ...
}:

{
  # ── Locale & timezone ───────────────────────────────────────────────────
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  # Per-category overrides. en_DK gives ISO 8601 dates.
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IE.UTF-8";
    LC_IDENTIFICATION = "en_IE.UTF-8";
    LC_MEASUREMENT = "en_IE.UTF-8";
    LC_MONETARY = "en_IE.UTF-8";
    LC_NAME = "en_IE.UTF-8";
    LC_NUMERIC = "en_IE.UTF-8";
    LC_PAPER = "en_IE.UTF-8";
    LC_TELEPHONE = "en_IE.UTF-8";
    LC_TIME = "en_DK.UTF-8";
  };

  # ── User account ────────────────────────────────────────────────────────
  users.users.gdmsl = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input"
      "scanner"
      "lp"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAB8kpIznKx9IS+KAl/bDbjzZotnX9J+LugmAVSXhclZdYKxqA69eCgFjzQBYKBDo8m76ui9B3Nemvzw+7ABDyjf3dllhMClZr9nBVkAdZ+1QZlNj4D/pNXZxDM8CxyqWstDMh7ZyMKQ+7NG22NDbOc2/vrgwdNazzzVX5kINCQX59cynMFQtcxG39+j9P5/CWt7VfiYWcp4IKkNapeykLqTX4HH1XljVBcJoOzlxuHf2ywvtQZ3VLnTBB8T2+nJNhlbOKs4VGAXS2iY8TEukuIuGJ3bdDIcZ1qHy6KS8skFraiE63nx5XOVfX6HoweHi5q+9pj/3hdRIZDRiXDlAj5qOwDNcPWfCpzBthXOVlGoVgrJqBkBV0A6dqJs1aGenBlLknyQZdXXdRNucXRYymhogs8y+nyoQao52L1xQXaBj7534Trb6Hgf6qswRuuHC3b+jmSzFBMtmtsXeNmqx3Mhz/4rZpm4bhM5hvfPpNchN5Owi0cidyMYmuZmoHyClq80PH1Wbyc7W2oXUm42f0SvCFqjOJ3cPGQ3mXuYKtp2FiyWFftKbBcLBN6flnEyNhf0FAuqTORGqNv48AbZ40oldJ30nDugc9J/R0A+nQBjrX34TNjnPgqxYAI02nvxLw0AD+d/nQEmY91BF02VXZ5NHuIlXJXSfpsWxIaNA5iNBSst0dudsmn1cTp0Y/NTOWiE2vRwunG6OImxWLSUa2vxY3FzGqbQ6+aoa27DjCPN5ihAKFGyqHAR48gdBQ8uyIlh6GaxO3p24TBViHCEnO13mx1n34O9apaS05tsT4BQBunM7hOgdPtENJv/Zp8pIK2VJt4jvwtOCzmTKUqkY6oUEySCHXHNsl5OanFySNctlZBxd32Fxj6Sbxl4eWLYBYTWZuBk2jHJpMdwR5APY2R2YLI2VTxD88wt7IXhfmiD288WdCoqRyLW4A3UwFz7i4Mq030Zin0yPOF0RXc/jELz5ybD39mUCyfQHjL7Vu5IErL7tpDiLZZbwQQP1CrMlPW1WGdU9yehYWkAP/rZN8yW89EqHomEyGxgiJomYChEiYXvZFuqEAbqL+Zh8tz8hTAVm911LtbbEqkK4oiMcl8r5tSrRMBmJAuQs45kYsu9bgDE3vhMSvLIVOrR1ycJwgMDhIPjCXhth5eLMwVAOG68qsNStRK5ikoGw9i9+Zszq+FFDJmSeTpAFhfmeRcULB9sk4yJ48/dVjmJyhmQfKL4GWCTsQIA/VzazmylywlHo+3asyy3fr7dkM/bxapbZWDMARq0uMEPGz7wDsRADPVGVz5WEcKvy65r9cHZwDYWeTILwcN6h0XQkg4KBCQMKh6y6zVsClwnM55HDjX4+stzJqoKxzfqw7HCURrAKOYUov4nekS6S0oPotwp9XaLpAtvYc/Sbqu1rM3aZTxI92yRBK1GsatOVciOLfugrvNp+Oj4gZrdkt4KYLQJqnScf78ZW7vTp5TTV7H/bwNjI8OCisUwzN4UUhB30ZfdKwXxgbsQvJrmK0dgG/nMdF7il9dJZfvCzuNT6nz6e9Rv6toKCowEc1vQDYDXgmd7RQnWiI9FFB4R8Z1jXDE7snBdpWsMWQO/847uJ6Rn3g10iUbt7OIeIq06ab/ShTit6Sx0zBfOQVj8fpbQTuhqgHjyf+PIFdQ9TfxzYIBgfqwvV2b3P2fa1nT2HvbbrHQIJGSRYvIlprQefCiIb3i+PvYrpfpH0Hl0IL4f25RjujP6+zGUOLdeTGcmjgJ8q2WWlgbFlfqC3UxdPtHh4XR8MwdH5y gdmsl-yara"
    ];
    shell = pkgs.fish;
  };

  # Required for fish to work as a login shell.
  programs.fish.enable = true;
  programs.fuse.enable = true; # setuid wrapper, so users can mount FUSE filesystems

  # ── Networking ──────────────────────────────────────────────────────────
  networking.networkmanager = {
    enable = true;
    # Lets NetworkManager configure the Unistra Fortinet SSL VPN.
    # networkmanager-fortisslvpn was removed from nixpkgs as insecure, so we use
    # the OpenConnect plugin instead: pick the "Fortinet" protocol when creating
    # the VPN connection and it speaks the same protocol via openconnect.
    plugins = with pkgs; [ networkmanager-openconnect ];
  };
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
    allowedTCPPorts = [
      22
      22000
    ]; # SSH + Syncthing
    allowedUDPPorts = [ 21027 ]; # Syncthing discovery
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      # Otherwise PAM still offers its own prompts, such as the fingerprint reader.
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Remote shell that survives roaming and high latency. Installs client and
  # server and opens UDP 60000–61000; the handshake still goes over SSH.
  programs.mosh.enable = true;

  # ── Network diagnostics ─────────────────────────────────────────────────
  # These need raw sockets. The modules install them with capability
  # wrappers, so they run without sudo.
  programs.mtr.enable = true; # traceroute + ping per hop (try: mtr 1.1.1.1)
  programs.bandwhich.enable = true; # live bandwidth per process / connection

  # ── DNS ─────────────────────────────────────────────────────────────────
  # Keeps DNS servers per interface, so each VPN answers for its own domains.
  # With plain resolvconf, Tailscale and NetBird both claim all of
  # /etc/resolv.conf, and whichever wrote last (after a wake or a Wi-Fi change)
  # cuts off the other's names.
  services.resolved = {
    enable = true;
    settings.Resolve.MulticastDNS = false; # Avahi does mDNS, see Printing
  };

  # ── Tailscale (mesh VPN to homelab) ─────────────────────────────────────
  services.tailscale.enable = true;
  # Strict reverse path filtering drops return packets from Tailscale.
  networking.firewall.checkReversePath = "loose";
  # The unit restarts on failure, but with systemd's default delay of 100ms it
  # soon hits the start limit and stays down.
  systemd.services.tailscaled.serviceConfig.RestartSec = "5s";

  # ── NetBird (company VPN) ───────────────────────────────────────────────
  # Another WireGuard mesh, run by a root daemon on interface wt0 (port 51820,
  # no clash with Tailscale). `ui` adds a tray icon to connect/disconnect.
  # Login is not declarative: run `netbird up` once after rebuilding.
  # "client" lets us use routes other peers advertise without routing ourselves.
  # NB_MANAGEMENT_URL points `netbird up` at the company server by default.
  services.netbird = {
    enable = true;
    ui.enable = true;
    useRoutingFeatures = "client";
    clients.default.environment.NB_MANAGEMENT_URL = "https://vpn.qperfect.io";
  };

  # ── GPU ─────────────────────────────────────────────────────────────────
  # VA-API and VDPAU, for hardware video decode.
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      libva
      libva-vdpau-driver
      libvdpau-va-gl
    ];
  };

  # ── Laptop power management ────────────────────────────────────────────
  services.power-profiles-daemon.enable = true;

  # ── Lid / power button / sleep ──────────────────────────────────────────
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleLidSwitchDocked = "suspend-then-hibernate";
    HandlePowerKey = "suspend-then-hibernate";
  };

  systemd.sleep.settings.Sleep = {
    # Longest it may stay suspended before hibernating. systemd hibernates
    # sooner if it estimates the battery won't last that long.
    HibernateDelaySec = "12h";
  };

  # Make the hibernation image as small as possible. With the default (2/5 of
  # RAM) the kernel leaves too little free memory, and amdgpu then needs more
  # while saving VRAM, so creating the image fails with "Not enough free
  # memory". A smaller image pushes more to swap first and leaves headroom.
  systemd.tmpfiles.settings.hibernate."/sys/power/image_size".w.argument = "0";

  # Per-user services (syncthing, polkit agent, onedrive, vicinae, noctalia,
  # hypridle, udiskie) live in home/services.nix — they need the user's
  # session and keyring.

  # ── Containers ──────────────────────────────────────────────────────────
  virtualisation.podman = {
    enable = true;
    dockerCompat = true; # `docker` runs podman
    # Lets compose services reach each other by name instead of by IP.
    defaultNetwork.settings.dns_enabled = true;
  };

  # ── nix-ld (running non-Nix binaries) ───────────────────────────────────
  # Pre-built Linux binaries expect a dynamic linker at
  # /lib64/ld-linux-x86-64.so.2, which doesn't exist on NixOS. nix-ld puts a
  # shim at that path which hands off to the real linker.
  #
  # If something fails with `cannot open shared object file: libfoo.so.N`, add
  # the package that provides it to the list below and rebuild.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++, libgcc_s
      zlib
      openssl
      curl
      icu # Node, .NET, Java tooling
      libxml2
      libxslt
      nss # browsers, Electron
      nspr
      libGL
    ];
  };

  # ── Hardware services ───────────────────────────────────────────────────
  services.fwupd.enable = true;
  services.upower.enable = true; # battery state, read by noctalia
  hardware.sensor.iio.enable = true; # rotation and ambient light sensors

  # /tmp lives on the root disk, so leftovers (killed nix-shells, build
  # scratch) pile up across sessions. Wipe it at every boot.
  boot.tmp.cleanOnBoot = true;

  # ── Extra filesystem support ────────────────────────────────────────────
  # The kernel can already mount these; what this adds is the userspace tools
  # (mkfs, fsck, repair) and the drivers in the initrd, in case one of them
  # ever has to be mounted during early boot.
  boot.supportedFilesystems = {
    btrfs = true;
    f2fs = true;
    xfs = true;
    # ntfs pulls in ntfs3g and its mount helper. It belongs here rather than in
    # home packages because udisks2 runs as a system daemon and looks for
    # mount.ntfs-3g on the system path, not in a user profile.
    ntfs = true;
  };

  # ── Disk management GUI ─────────────────────────────────────────────────
  # GNOME Disks (launcher: "Disks"), for partitioning and formatting. It shells
  # out to the mkfs tools above, so it can write any of those filesystems. Its
  # polkit prompts are answered by the agent in home/services.nix.
  programs.gnome-disks.enable = true;

  # ── Bluetooth ───────────────────────────────────────────────────────────
  hardware.bluetooth.enable = true;
  services.blueman.enable = false; # UI provided by noctalia-shell instead

  hardware.bluetooth.settings = {
    General = {
      # Battery reporting and AAC/aptX codec negotiation.
      Experimental = true;
      # Leave KernelExperimental off. It turns on BlueZ LE Audio, which this
      # adapter and kernel can't fully support — the symptom is
      # `bap_detached: Unable to find bap session` on every shutdown. Only
      # needed for Auracast or LE Audio hearing aids.
      # KernelExperimental = true;
    };
    Policy = {
      # When bluetoothd starts (boot or post-resume restart), automatically
      # power on the adapter and reconnect trusted devices. Without this the
      # adapter stays "off" until you toggle it manually in the shell tray.
      AutoEnable = true;
    };
  };

  # The RTL8852CU Bluetooth adapter corrupts frames and mass-disconnects if it
  # is allowed to autosuspend.
  boot.extraModprobeConfig = "options btusb enable_autosuspend=0";

  # The portable SSD's Realtek RTL9210 enclosure (0bda:9210) times out and
  # resets under sustained writes in UAS mode, which makes btrfs abort and go
  # read-only. The `u` flag makes the kernel use the slower but stable
  # usb-storage driver for it. It's in this shared module so it applies both
  # when nomad boots from the SSD and when yara mounts it.
  boot.kernelParams = [ "usb-storage.quirks=0bda:9210:u" ];

  services.udev.extraRules = ''
    # Realtek RTL8852CU Bluetooth: disable USB autosuspend
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="5852", ATTR{power/autosuspend}="-1"

    # Enable TRIM on the portable SSD (Crucial P3 Plus in a Realtek RTL9210
    # USB enclosure). The kernel defaults this drive to provisioning_mode
    # "full", which reports as no discard support at all and silently disables
    # TRIM. The bridge does handle SCSI UNMAP, so switch it to "unmap".
    #
    # Check with: lsblk -D /dev/sda   (DISC-MAX should be non-zero)
    #
    # ATTRS{} matches on the parent SCSI device, ATTR{} writes on the scsi_disk
    # one. The model is space-padded, so the glob matters — an exact match just
    # never fires. Matching on vendor+model keeps it off every other disk.
    ACTION=="add|change", SUBSYSTEM=="scsi_disk", ATTRS{vendor}=="CT500P3P", ATTRS{model}=="SSD8*", ATTR{provisioning_mode}="unmap"
  '';

  # Raw HID can carry keystrokes, so only the user at the machine gets it, and
  # only for the devices that need it. Another VIA keyboard needs its own line.
  # KERNELS matches bus:vendor:product, over USB and Bluetooth alike.
  #
  # Not in extraRules: `uaccess` only works in a file sorted before
  # 73-seat-late.rules.
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/70-hidraw.rules" ''
      # NuPhy, for VIA in the browser
      SUBSYSTEM=="hidraw", KERNELS=="*:19F5:*", TAG+="uaccess"
      # Logitech, for Solaar
      SUBSYSTEM=="hidraw", KERNELS=="*:046D:*", TAG+="uaccess"
    '')
  ];

  # Bluetooth after resume: the adapter re-enumerates and its firmware
  # sometimes wedges, so restarting bluetoothd alone isn't enough — it binds
  # before hci0 reappears, or binds to an adapter the driver wrongly thinks is
  # alive. Either way it starts but doesn't work.
  #
  # So: kill bluetoothd outright (a graceful stop waits 90s on a dead handle),
  # reload the driver to force clean re-enumeration, clear any rfkill soft
  # block, wait for the adapter, then start it again.
  powerManagement.resumeCommands = ''
    ${pkgs.systemd}/bin/systemctl kill -s SIGKILL bluetooth.service || true

    # Force a clean driver/adapter re-init. -r unloads, modprobe reloads.
    # The btusb option from boot.extraModprobeConfig (enable_autosuspend=0)
    # is re-applied automatically by the kernel's modprobe.d lookup.
    ${pkgs.kmod}/bin/modprobe -r btusb || true
    ${pkgs.kmod}/bin/modprobe btusb || true

    ${pkgs.util-linux}/bin/rfkill unblock bluetooth || true

    # Wait up to 5s for the adapter to enumerate. Without this wait,
    # bluetoothd starts before hci0 exists and silently fails to bind.
    for i in $(seq 1 50); do
      [ -e /sys/class/bluetooth/hci0 ] && break
      sleep 0.1
    done

    ${pkgs.systemd}/bin/systemctl start bluetooth.service
  '';

  # ── PKI / trusted certificates ──────────────────────────────────────────
  # The homelab's own CA, valid until March 2036. It has no name constraints, so
  # whoever holds its key can impersonate any site to these hosts.
  security.pki.certificateFiles = [ ./ca.pem ];

  # ── Printing & scanning ─────────────────────────────────────────────────
  # Both home printers (Brother DCP-L2667DW, MFC-L2710DW) speak IPP Everywhere
  # (AirPrint) for printing and eSCL/WSD for scanning, so no Brother drivers are
  # needed: CUPS and SANE talk to them over the network with generic protocols.
  services.printing.enable = true; # web UI on localhost:631

  # mDNS lets the machine find printers on the LAN by themselves. With avahi on,
  # cups-browsed also starts and adds any IPP Everywhere printer it sees as a
  # queue automatically. nssmdns4 makes `*.local` hostnames resolve.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true; # mDNS replies are UDP 5353
  };

  # SANE is the scanning layer. sane-airscan adds the eSCL and WSD protocols,
  # which is how both Brothers expose their scanners on the network.
  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.sane-airscan ];
  };

  # The office copier (Toshiba e-STUDIO2528A, CESQ) can't be discovered: mDNS stays
  # on the local network and doesn't cross the Unistra VPN. So it's declared
  # here instead, and ensure-printers.service adds the queue at boot. It only
  # prints while the VPN is up; jobs sent without it wait in the queue.
  #
  # IPP is off on the copier, so this sends PostScript over a raw socket (port
  # 9100), through Toshiba's own driver (./toshiba-mono.nix). Unlike a generic
  # PostScript one, it knows the copier's trays, finisher and department codes.
  # To set a department code: system-config-printer → Printer Options, or
  # DeptCode = "True" plus DCDigit1..5 in ppdOptions below.
  services.printing.drivers = [ (pkgs.callPackage ./toshiba-mono.nix { }) ];

  hardware.printers.ensurePrinters = [
    {
      name = "Toshiba_CESQ";
      description = "Toshiba e-STUDIO2528A (CESQ office)";
      location = "CESQ, Unistra";
      deviceUri = "socket://copieurcesq.isis.unistra.fr:9100";
      # Path relative to the driver's share/cups/model; `lpinfo -m` lists them.
      model = "Toshiba/TOSHIBA_MonoMFP_CUPS.gz";
      ppdOptions = {
        ModelSelection = "e-STUDIO4528ASeries"; # the 2528A is in this series
        PageSize = "A4";
      };
    }
  ];

  # Printer manager GUI: add, remove, set defaults, print a test page.
  # Scanning app (simple-scan) is in home/packages.nix.
  programs.system-config-printer.enable = true;

  # ── Graphics tablet (XP-Pen Star G640S) ─────────────────────────────────
  # OpenTabletDriver reads the tablet's raw HID in userspace and emits a
  # virtual pointer, so it behaves the same on any compositor. Preferred over
  # the kernel driver here because niri can only map a tablet to a whole output
  # and can't rebind its buttons; otd-gui can do both.
  #
  # This one option installs the CLI and GUI, ships the udev rules, runs the
  # daemon with your graphical session, and blacklists the kernel drivers so
  # they don't fight over the device.
  #
  # First time: plug in, run `otd-gui`, set the display and area on the Output
  # tab and buttons on Bindings, then save presets (Presets → Save As) named
  # e.g. "laptop" and "external". Mod+Alt+T switches between them (see the
  # tablet-preset script in home/scripts.nix). `otd detect` checks it's seen.
  hardware.opentabletdriver.enable = true;

  # ── Audio ───────────────────────────────────────────────────────────────
  services.pulseaudio.enable = false; # PipeWire replaces it
  services.pipewire =
    let
      # PipeWire and WirePlumber from the pinned nixpkgs-pipewire input (see
      # flake.nix). Both must come from it: WirePlumber loads the Bluetooth
      # plugin from the PipeWire it was built against.
      pinned = import inputs.nixpkgs-pipewire {
        inherit (pkgs) config;
        inherit (pkgs.stdenv.hostPlatform) system;
      };
    in
    {
      enable = true;
      package = pinned.pipewire;
      wireplumber.package = pinned.wireplumber;
      alsa.enable = true;
      alsa.support32Bit = true; # for 32-bit apps/games
      pulse.enable = true;
    };

  # ── Login screen ────────────────────────────────────────────────────────
  # tuigreet remembers which session you last used and starts that.
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --cmd niri-session";
        user = "greeter";
      };
    };
  };
  # So logging in also unlocks the keyring.
  security.pam.services.greetd.enableGnomeKeyring = true;

  # hyprlock gets its own PAM stack, password-only. Fingerprint is handled by
  # hyprlock's own fprintd support (raw/hypr/hyprlock.conf), which runs
  # alongside the password field — having PAM do it too means two things
  # competing for the sensor. Hosts without a reader need the PAM stack too.
  security.pam.services.hyprlock.fprintAuth = false;

  systemd.tmpfiles.rules = [
    "d /var/cache/tuigreet 0755 greeter greeter -"
    "d /home/gdmsl/Personal 0700 gdmsl users -"
  ];

  # ── Compositors ─────────────────────────────────────────────────────────
  # Both are enabled; pick one at the login screen.
  programs.niri.enable = true; # scrolling tiling compositor
  programs.hyprland.enable = true; # dynamic tiling compositor

  # ── Desktop portals ────────────────────────────────────────────────────
  # Portals give sandboxed apps file pickers, screen sharing and so on. The
  # niri and hyprland modules install the backends:
  #
  #   hyprland — its own portal, talks to Hyprland's IPC
  #   gnome    — used under niri, which has no portal of its own. It's the only
  #              backend that does screen sharing there, so Firefox screen share
  #              needs it. The niri module selects it.
  #   gtk      — fallback for file pickers and settings. No screen sharing.
  #
  # The keys below match $XDG_CURRENT_DESKTOP, which each session sets.
  xdg.portal = {
    enable = true;
    config = {
      common.default = [ "gtk" ];
      hyprland.default = [
        "hyprland"
        "gtk"
      ];
    };
  };

  # ── Fonts ───────────────────────────────────────────────────────────────
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.fira-code
      nerd-fonts.droid-sans-mono
      inter
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji

      # The google-fonts collection is ~1.5 GB, so pick out just the families
      # needed. Add more names to the list as required.
      (google-fonts.override { fonts = [ "Rajdhani" ]; })

      cascadia-code

      # Microsoft's Office font. Not in nixpkgs because of its licence, so it's
      # packaged in ./aptos.nix from a zip in third-party/.
      (pkgs.callPackage ./aptos.nix { })
    ];
    # What apps get when they don't ask for a specific font.
    fontconfig.defaultFonts = {
      serif = [ "Noto Serif" ];
      sansSerif = [
        "Inter"
        "Noto Sans"
      ];
      monospace = [
        "FiraCode Nerd Font"
        "Maple Mono NF"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  # ── Security ────────────────────────────────────────────────────────────
  # polkit is what raises "enter your password to do X" prompts; the graphical
  # agent that answers them is in home/services.nix.
  security.polkit.enable = true;
  # Setuid pkexec is opt-in; ventoy-gui needs it to elevate.
  security.polkit.enablePkexecWrapper = true;
  services.gnome.gnome-keyring.enable = true;

  # ── System packages ─────────────────────────────────────────────────────
  # Deliberately short: only what's wanted in a TTY recovery session or on
  # root's PATH. Everything user-facing lives in home/packages.nix, so nothing
  # ends up built into two profiles.
  environment.systemPackages = with pkgs; [
    neovim
    git
    htop
    tmux
    zellij
    curl

    # Hardware diagnostics. Here rather than in the user profile so they're on
    # root's PATH — `sudo lspci -k` and friends need root for full detail.
    lshw
    pciutils # lspci
    usbutils # lsusb

    # Network diagnostics. Here so they're on root's PATH, since tcpdump and
    # some nmap scans need root. mtr and bandwhich are enabled above.
    tcpdump # packet capture on the CLI (try: sudo tcpdump -i any port 53)
    dnsutils # dig / nslookup — DNS queries
    doggo # friendlier dig: colors, tables, DoH/DoT
    termshark # Wireshark-like TUI over tshark (try: sudo termshark -i any)
    nmap # host and port scanning (try: nmap -sn 192.168.1.0/24)

    # Used by unlock-personal, see home/personal-vault.nix
    gocryptfs

    # So SSH'ing in from a kitty terminal gets the right terminfo
    kitty.terminfo
  ];

  nixpkgs.config = import ./nixpkgs-config.nix lib;

  # ── Nix daemon settings ─────────────────────────────────────────────────
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
  };
}
