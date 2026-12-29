# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  flake.nix — The entry point of this entire configuration                  ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# A "flake" is Nix's way of defining a reproducible project. Think of it like
# a package.json or Cargo.toml but for your entire system. It has two parts:
#
#   inputs  — External dependencies (other flakes, repos, packages).
#   outputs — What this flake produces (a NixOS system, a Home Manager config).
#
# The flake.lock file (auto-generated) pins every input to an exact commit,
# so builds are reproducible: same inputs → same result, every time.
#
# Quick reference:
#   sudo nixos-rebuild switch --flake .#yara    — rebuild the full NixOS system
#   home-manager switch --flake .#gdmsl         — rebuild just the user environment
#   nix flake update                            — update all inputs to latest
{
  description = "gdmsl - yara NixOS system + Home Manager user config";

  # ── Inputs ────────────────────────────────────────────────────────────────
  # Each input is a dependency fetched from a URL (usually a GitHub flake).
  # "follows" means "use the same nixpkgs that I declared above" — this avoids
  # downloading multiple copies of nixpkgs and keeps everything consistent.
  inputs = {
    # The main Nix package repository. "nixos-unstable" is the rolling-release
    # channel with the latest packages (as opposed to stable release branches).
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Pinned nixpkgs used *only* for logseq. On current nixpkgs, logseq isn't on
    # the binary cache and its from-source build hangs at the Electron packaging
    # step. This older revision produces a logseq output that's already built in
    # our /nix/store, so the rebuild reuses it instead of recompiling. No
    # `follows` on purpose — we want its own logseq and matching dependencies.
    # Revisit (and drop this input) once upstream logseq builds/caches cleanly.
    nixpkgs-logseq.url = "github:NixOS/nixpkgs/567a49d1913ce81ac6e9582e3553dd90a955875f";

    # Pinned nixpkgs used *only* for zotero. Zotero 10 needs Firefox ESR 140,
    # but nixpkgs builds it against firefox-esr-153, and 153.4 changed how
    # ActorManagerParent registers actors, so Zotero's fetch_xulrunner patching
    # aborts ("AboutTranslations ... not found"). This revision (firefox 153.3)
    # still builds, and its zotero output is already in our /nix/store.
    # Drop once NixOS/nixpkgs#569006 (revive Firefox 140 for zotero) lands.
    nixpkgs-zotero.url = "github:NixOS/nixpkgs/7a0f122f5090cf4c2ade2a13a0e229d4e19ba71f";

    # Pinned nixpkgs used *only* for PipeWire and WirePlumber. PipeWire 1.6.11
    # sends nothing to Bluetooth headsets in call mode (HFP): the mic works but
    # the earbuds stay silent. 1.6.9 from this revision works, and its build is
    # already in our /nix/store. Drop once a newer PipeWire fixes it.
    nixpkgs-pipewire.url = "github:NixOS/nixpkgs/1d060086d60cb76a40cf37109f979d88a5bd6396";

    # Hardware-specific tweaks (kernel params, firmware, power) for well-known
    # laptop/desktop models. Provides a NixOS module for our ThinkPad.
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # disko: describes disk layouts (partitions, LUKS, filesystems) in Nix
    # instead of running fdisk/cryptsetup/mkfs by hand. Used by `nomad`; see
    # system/disko-nomad.nix.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # deploy-rs: pushes a NixOS config to another machine over SSH and rolls it
    # back if that machine stops answering. See the Makefile.
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home Manager: manages dotfiles and user-level programs declaratively.
    # `inputs.nixpkgs.follows = "nixpkgs"` ensures it uses our nixpkgs above.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Third-party flakes for desktop utilities
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
    };

    vicinae = {
      url = "github:vicinaehq/vicinae";
      # Must share our nixpkgs: a separate copy ships a mismatched Qt/libglvnd
      # that can't load the system mesa driver, and vicinae aborts on toggle.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    anyrun = {
      url = "github:anyrun-org/anyrun";
      # Don't override nixpkgs — breaks their binary cache
    };

    # nvf (Neovim Flake): a framework for configuring Neovim entirely in Nix,
    # without writing Lua files by hand.
    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # bimbumbam: a Wayland fullscreen toddler keyboard-basher (Rust). Built
    # from its own flake; `follows = "nixpkgs"` so we don't pull a second copy.
    bimbumbam = {
      url = "github:gdmsl/bimbumbam";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # hub: terminal homepage (coding agents, services, todos, projects); set
    # up in home/hub.nix. A private repo on the homelab Forgejo, so only
    # machines that can reach it can build it. Follows main, which only
    # receives releases.
    hub = {
      url = "git+ssh://forgejo@vestara:2222/gdmsl/hub.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ciel: the floating voice assistant orb, private on the homelab Forgejo
    # like hub. Inputs are fetched only when a configuration uses them, and
    # only yara's does (see below), so the other profiles still build on
    # machines that can't reach vestara. Follows main, which only receives
    # releases.
    ciel = {
      url = "git+ssh://forgejo@vestara:2222/gdmsl/ciel.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # luciole: Noctalia's Wayland file manager. Upstream ships the package and
    # a Home Manager module; see home/desktop/luciole.nix.
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # ── Outputs ───────────────────────────────────────────────────────────────
  # The output function receives all resolved inputs and produces the actual
  # configurations. The `@inputs` syntax captures all inputs into one attrset
  # so we can pass them to modules that need them (e.g., nvf, vicinae).
  outputs = { self, nixpkgs, nixos-hardware, home-manager, noctalia, ... }@inputs:
    let
      system = "x86_64-linux";

      # deploy-rs's own lib with nixpkgs' prebuilt package, so nothing gets
      # compiled from source.
      deployLib = (nixpkgs.legacyPackages.${system}.appendOverlays [
        inputs.deploy-rs.overlays.default
        (final: prev: {
          deploy-rs = {
            inherit (nixpkgs.legacyPackages.${system}) deploy-rs;
            inherit (prev.deploy-rs) lib;
          };
        })
      ]).deploy-rs.lib;

      # We need a pkgs with `allowUnfreePredicate` baked in so the standalone
      # home-manager paths (gdmsl, gdmsl-tty) can install unfree CLIs/apps
      # without `NIXPKGS_ALLOW_UNFREE=1 ... --impure`. The NixOS module path
      # already sets this in system/default.nix, but `homeConfigurations` runs
      # outside that scope and would otherwise refuse `claude-code`, `discord`,
      # etc. Keep this list in sync with system/default.nix's allowlist.
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) [
          "acli"
          "acli-unwrapped"
          "antigravity-cli"
          "aptos-fonts"
          "aptos-fonts.zip"  # requireFile src derivation also inherits the unfree license
          "claude-code"
          "corefonts"
          "discord"
          "discord-unwrapped"  # discord is a wrapper; the inner drv is evaluated too
          "microsoft-edge"
          "logseq"
          "slack"
          "spotify"
          "ventoy-gtk3"  # the GTK variant renames the derivation from `ventoy`
          "vista-fonts"
          "zoom"
        ];
        # Logseq bundles an end-of-life Electron, and Ventoy ships unauditable
        # binary blobs; Nix would otherwise refuse to build either. These are
        # exact name+version strings, so a package bump breaks them.
        # Keep in sync with system/default.nix's permittedInsecurePackages.
        config.permittedInsecurePackages = [
          "electron-39.8.10"
          "ventoy-gtk3-1.1.18"
        ];
      };

      # Absolute path to this repo on disk. Used by mkOutOfStoreSymlink to
      # create live symlinks (so changes to raw/ files take effect without
      # rebuilding). Change this if you clone the repo elsewhere.
      dotfilesPath = "/home/gdmsl/dotfiles";
    in {
      # ── NixOS system configuration ──────────────────────────────────────
      # This defines the *entire operating system*: kernel, services, users,
      # system packages, boot loader, etc.
      # Usage: sudo nixos-rebuild switch --flake .#yara
      nixosConfigurations.yara = nixpkgs.lib.nixosSystem {
        inherit system;
        # `specialArgs` passes extra arguments to every NixOS module so they
        # can access our flake inputs.
        specialArgs = { inherit inputs; };
        modules = [
          # Hardware-specific NixOS module for this exact laptop model
          nixos-hardware.nixosModules.lenovo-thinkpad-e14-amd
          # Shared system configuration (see system/default.nix)
          ./system
          # This laptop's disks and boot loader. Listed here rather than
          # imported by ./system, because ./system is shared with nomad.
          ./system/hardware.nix
          # Integrate Home Manager as a NixOS module — this means the user
          # environment is rebuilt together with the system in one command.
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;         # share the system's nixpkgs
            home-manager.useUserPackages = true;        # install user pkgs to /etc/profiles
            home-manager.backupFileExtension = "hm-backup"; # back up conflicting files
            home-manager.extraSpecialArgs = { inherit inputs dotfilesPath; };
            home-manager.users.gdmsl = {
              imports = [
                ./home           # user config entry point
                ./home/mail.nix  # notmuch mail; yara only for now
                ./home/ciel.nix  # ciel assistant orb, data in ~/Personal
              ];
            };
          }
        ];
      };

      # ── Portable SSD system ─────────────────────────────────────────────
      # NixOS on the external SSD: encrypted storage plus a full desktop that
      # boots on arbitrary x86_64 machines, and can install NixOS onto others.
      #
      # It reuses ./system and ./home unchanged, so the shell, Neovim, Firefox
      # and CLI tools are the same as yara's. nomad.nix supplies the boot and
      # disk config and switches off the laptop-specific bits. No
      # nixos-hardware module here on purpose — nothing may assume the machine.
      #
      # Installing onto the mounted SSD, from another machine:
      #   sudo nixos-install --flake .#nomad --root /mnt
      # Rebuilding while running on it:
      #   sudo nixos-rebuild switch --flake .#nomad
      nixosConfigurations.nomad = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          # disko provides the partitions, LUKS containers and every
          # fileSystems entry. Importing it changes nothing on disk.
          inputs.disko.nixosModules.disko
          ./system/disko-nomad.nix
          # Shared system configuration
          ./system
          # Boot loader, initrd drivers, hardware opt-outs
          ./system/nomad.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs dotfilesPath; };
            home-manager.users.gdmsl = {
              imports = [ ./home ];
              # Here ~/Personal is a btrfs subvolume mounted at boot, not a
              # gocryptfs vault, so there's nothing to unlock. Nothing else in
              # ./home cares which of the two it is.
              my.personalVault.backend = "system";
            };
          }
        ];
      };

      # ── Always-on agent box ─────────────────────────────────────────────
      # ThinkBook 14s Yoga that runs Claude Code sessions in zellij, reached
      # over SSH, with its touchscreen on the wall as a read-only view.
      # It shares ./system with yara but gets the headless home profile, so
      # the shell and editor match without any desktop on top. See
      # docs/shed.md.
      #
      # There's no nixos-hardware module for this model, so it takes the
      # generic Intel laptop ones.
      nixosConfigurations.shed = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          nixos-hardware.nixosModules.common-cpu-intel
          nixos-hardware.nixosModules.common-pc-laptop
          nixos-hardware.nixosModules.common-pc-laptop-ssd
          ./system
          ./system/shed.nix
          ./system/shed-hardware.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs dotfilesPath; };
            home-manager.users.gdmsl.imports = [ ./home/tty.nix ./home/ssh.nix ];
          }
        ];
      };

      # `make deploy <name>` applies one of these configs over SSH.
      #
      # Everything running as gdmsl includes the coding agents, so root stays
      # behind a password: deploy-rs asks for it instead of relying on
      # passwordless sudo. Building on the target avoids making gdmsl a trusted
      # Nix user there, which would amount to the same thing.
      deploy.nodes = nixpkgs.lib.genAttrs [ "yara" "nomad" "shed" ] (host: {
        hostname = host;
        sshUser = "gdmsl";
        remoteBuild = true;
        interactiveSudo = true;
        profiles.system = {
          user = "root";
          path = deployLib.activate.nixos self.nixosConfigurations.${host};
        };
      });

      # The CLI from the same nixpkgs as the activation wrapper above.
      packages.${system}.deploy-rs = nixpkgs.legacyPackages.${system}.deploy-rs;

      # ── Standalone Home Manager ─────────────────────────────────────────
      # For use on machines where you don't control the NixOS system config
      # (e.g., a work server with Nix installed on Ubuntu).
      # Usage: home-manager switch --flake .#gdmsl
      homeConfigurations."gdmsl" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs dotfilesPath; };
        modules = [ ./home ];
      };

      # ── Headless / SSH-only profile ─────────────────────────────────────
      # Trimmed home-manager config for machines you only ever SSH into:
      # shell stack + neovim + zellij/tmux + git + CLI tools, no desktop.
      # See home/tty.nix for the full module.
      # Usage on a fresh box (Nix installed, no global home-manager):
      #   nix run github:nix-community/home-manager -- switch \
      #       --flake github:gdmsl/dotfiles#gdmsl-tty
      homeConfigurations."gdmsl-tty" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs dotfilesPath; };
        modules = [ ./home/tty.nix ];
      };

      # ── Work cluster ────────────────────────────────────────────────────
      # Same as gdmsl-tty, but home is on NFS at /nfs-home/gdmsl. Home Manager
      # refuses to activate when $HOME doesn't match home.homeDirectory.
      # Usage:
      #   nix run github:nix-community/home-manager -- switch \
      #       --flake github:gdmsl/dotfiles#gdmsl-cluster
      homeConfigurations."gdmsl-cluster" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs dotfilesPath; };
        modules = [
          ./home/tty.nix
          { home.homeDirectory = "/nfs-home/gdmsl"; }
        ];
      };

      # ── Flake templates ─────────────────────────────────────────────────
      # `nix flake init -t /home/gdmsl/dotfiles#<name>` copies the template's
      # files into the current directory. Use this to bootstrap new projects
      # with our standard tooling.
      #
      # Available templates:
      #   podman-project — compose.yaml + flake.nix + .envrc for a manually-
      #                    controlled per-project Podman dev environment.
      templates = {
        podman-project = {
          path = ./templates/podman-project;
          description = "Per-project Podman dev shell (compose.yaml + flake.nix + .envrc)";
        };
        default = self.templates.podman-project;
      };
    };
}
