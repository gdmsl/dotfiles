{
  description = "gdmsl's NixOS hosts and Home Manager profiles";

  inputs = {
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

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # Declarative disk layout, used by nomad (system/disko-nomad.nix).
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

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia-shell";

    vicinae = {
      url = "github:vicinaehq/vicinae";
      # Must share our nixpkgs: a separate copy ships a mismatched Qt/libglvnd
      # that can't load the system mesa driver, and vicinae aborts on toggle.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Doesn't follow our nixpkgs: that would break their binary cache.
    anyrun.url = "github:anyrun-org/anyrun";

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Fullscreen keyboard-basher for toddlers.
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

    # deskfolk: a game that shows coding agents as people in an office; set up
    # in home/deskfolk.nix for every NixOS host. Private on the homelab Forgejo
    # like hub. Follows main, which only receives releases.
    deskfolk = {
      url = "git+ssh://forgejo@vestara:2222/gdmsl/deskfolk-love.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixos-hardware,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      # deploy-rs's own lib with nixpkgs' prebuilt package, so nothing gets
      # compiled from source.
      deployLib =
        (nixpkgs.legacyPackages.${system}.appendOverlays [
          inputs.deploy-rs.overlays.default
          (_final: prev: {
            deploy-rs = {
              inherit (nixpkgs.legacyPackages.${system}) deploy-rs;
              inherit (prev.deploy-rs) lib;
            };
          })
        ]).deploy-rs.lib;

      # The standalone Home Manager profiles don't go through system/default.nix,
      # so they need the unfree and insecure allowances applied here.
      pkgs = import nixpkgs {
        inherit system;
        config = import ./system/nixpkgs-config.nix nixpkgs.lib;
      };

      specialArgs = { inherit inputs; };

      # A NixOS host with Home Manager built in; `home` is gdmsl's config.
      mkHost =
        { modules, home }:
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = modules ++ [
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = specialArgs;
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                users.gdmsl.imports = [
                  home
                  ./home/deskfolk.nix
                ];
              };
            }
          ];
        };

      # Home Manager on its own, for machines that don't run NixOS.
      mkHome =
        modules:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs modules;
          extraSpecialArgs = specialArgs;
        };
    in
    {
      nixosConfigurations = {
        # ThinkPad E14, the daily laptop.
        yara = mkHost {
          modules = [
            nixos-hardware.nixosModules.lenovo-thinkpad-e14-amd
            ./system
            ./system/hardware.nix
          ];
          home.imports = [
            ./home
            ./home/mail.nix
            ./home/ciel.nix
          ];
        };

        # Portable SSD that boots on arbitrary x86_64 machines. No
        # nixos-hardware module on purpose: nothing may assume the machine.
        # See docs/nomad.md.
        nomad = mkHost {
          modules = [
            inputs.disko.nixosModules.disko
            ./system/disko-nomad.nix
            ./system
            ./system/nomad.nix
          ];
          home = {
            imports = [ ./home ];
            # Here ~/Personal is a btrfs subvolume mounted at boot, not a
            # gocryptfs vault, so there's nothing to unlock.
            my.personalVault.backend = "system";
          };
        };

        # Always-on box for coding agents: a ThinkBook 14s Yoga, reached over
        # SSH, with the headless home profile. nixos-hardware has no module for
        # this model, so it takes the generic Intel laptop ones. See
        # docs/shed.md.
        shed = mkHost {
          modules = [
            nixos-hardware.nixosModules.common-cpu-intel
            nixos-hardware.nixosModules.common-pc-laptop
            nixos-hardware.nixosModules.common-pc-laptop-ssd
            ./system
            ./system/shed.nix
            ./system/shed-hardware.nix
          ];
          home.imports = [
            ./home/tty.nix
            ./home/ssh.nix
            ./home/antigravity.nix
          ];
        };
      };

      # `make deploy <name>` applies one of these configs over SSH.
      #
      # Everything running as gdmsl includes the coding agents, so root stays
      # behind a password: deploy-rs asks for it instead of relying on
      # passwordless sudo. Building on the target avoids making gdmsl a trusted
      # Nix user there, which would amount to the same thing.
      deploy.nodes = builtins.mapAttrs (host: nixos: {
        hostname = host;
        sshUser = "gdmsl";
        remoteBuild = true;
        interactiveSudo = true;
        profiles.system = {
          user = "root";
          path = deployLib.activate.nixos nixos;
        };
      }) self.nixosConfigurations;

      # The CLI from the same nixpkgs as the activation wrapper above.
      packages.${system}.deploy-rs = nixpkgs.legacyPackages.${system}.deploy-rs;

      # `nix fmt`
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      # For machines that don't run NixOS. See docs/standalone.md.
      homeConfigurations = {
        "gdmsl" = mkHome [ ./home ];

        # Shell, editor and CLI tools, for machines only reached over SSH.
        "gdmsl-tty" = mkHome [ ./home/tty.nix ];

        # Work cluster: same as gdmsl-tty, but home is on NFS. Home Manager
        # refuses to activate when $HOME doesn't match home.homeDirectory.
        "gdmsl-cluster" = mkHome [
          ./home/tty.nix
          { home.homeDirectory = "/nfs-home/gdmsl"; }
        ];
      };

      # `nix flake init -t /home/gdmsl/dotfiles#<name>` copies a template into
      # the current directory.
      templates = {
        podman-project = {
          path = ./templates/podman-project;
          description = "Per-project Podman dev shell (compose.yaml + flake.nix + .envrc)";
        };
        default = self.templates.podman-project;
      };
    };
}
