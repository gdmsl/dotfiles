dotfiles by GDMSL
=================

```
                                            ##
       ##                        :####      ##     ####
       ##              ##        #####      ##     ####
       ##              ##        ##                  ##
  :###.##   .####.   #######   #######    ####       ##       .####:    :#####.
 :#######  .######.  #######   #######    ####       ##      .######:  ########
 ###  ###  ###  ###    ##        ##         ##       ##      ##:  :##  ##:  .:#
 ##.  .##  ##.  .##    ##        ##         ##       ##      ########  ##### .
 ##    ##  ##    ##    ##        ##         ##       ##      ########  .######:
 ##.  .##  ##.  .##    ##        ##         ##       ##      ##           .: ##
 ###  ###  ###  ###    ##.       ##         ##       ##:     ###.  :#  #:.  :##
 :#######  .######.    #####     ##      ########    #####   .#######  ########
  :###.##   .####.     .####     ##      ########    .####    .#####:  . ####

```
## What this is

My NixOS and Home Manager configuration: packages, services, shell, editor and
desktop, described in `.nix` files.

## Hosts and profiles

NixOS hosts, each with Home Manager built in:

| Host | Machine | User environment | Guide |
|---|---|---|---|
| `yara` | ThinkPad E14, the daily laptop | desktop, mail, ciel | [`docs/yara.md`](docs/yara.md) |
| `nomad` | Portable encrypted SSD, boots on any x86_64 machine | desktop | [`docs/nomad.md`](docs/nomad.md) |
| `shed` | Always-on box for coding agents, used over SSH | headless | [`docs/shed.md`](docs/shed.md) |

Home Manager profiles, for machines that don't run NixOS
([`docs/standalone.md`](docs/standalone.md)):

| Profile | For |
|---|---|
| `gdmsl` | a machine with a desktop |
| `gdmsl-tty` | SSH-only boxes |
| `gdmsl-cluster` | the work cluster: `gdmsl-tty` with home in `/nfs-home/gdmsl` |

All hosts share `system/default.nix`. All hosts and profiles share
`home/common.nix`; the desktop ones add `home/default.nix`.

SSH keys and host entries are covered in [`docs/ssh.md`](docs/ssh.md).

## Installation

Clone to `~/dotfiles`. navi, hub and `nomad-mount` look for the checkout there.

`yara`, `nomad` and `gdmsl` use the `hub` input, `yara` also uses `ciel`, and
`yara`, `nomad` and `shed` use `deskfolk`.
All three are private repos on the homelab Forgejo, so building those needs SSH
access to it.

### On NixOS

The host configs name specific disks, so follow the guide for the host. To put
this config on other hardware, [add a host](#adding-a-host) first.

```bash
git clone https://github.com/gdmsl/dotfiles ~/dotfiles   # no git yet: nix-shell -p git
cd ~/dotfiles
third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
sudo nixos-rebuild switch --flake .#<host>
```

The Aptos font can't be downloaded by Nix, so every NixOS host needs the zip:
see [`third-party/README.md`](third-party/README.md).

### On another system

Install Nix, enable flakes, then apply a Home Manager profile as described in
[`docs/standalone.md`](docs/standalone.md).

```bash
sh <(curl -L https://nixos.org/nix/install) --daemon
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

## Everyday commands

Run from `~/dotfiles`.

```bash
sudo nixos-rebuild switch --flake .#yara   # apply system + user config
sudo nixos-rebuild build  --flake .#yara   # build without applying
nix flake update                           # update every input
nix flake update <input>                   # update just one
nix search nixpkgs <name>                  # find a package
nix fmt                                    # format the Nix files
```

The `Makefile` builds a host and deploys it to another machine over SSH.
`HOST` defaults to the config name:

```bash
make build shed                        # build here, change nothing
make deploy shed                       # build on the target and activate
make deploy shed HOST=192.168.1.50
make ssh shed
```

A deploy rolls back if the machine can't be reached afterwards (see
[`docs/shed.md`](docs/shed.md#rebuilding)).

Rolling back: pick an older generation from the boot menu, or

```bash
sudo nixos-rebuild switch --rollback
nixos-rebuild list-generations
```

`templates/podman-project` is a per-project Podman dev shell:

```bash
nix flake init -t ~/dotfiles#podman-project
```

## Adding a host

1. Write `system/<name>.nix` with `networking.hostName = "<name>";` and
   `system.stateVersion`, plus the boot loader, disks and hardware settings
   (`nixos-generate-config --show-hardware-config` is the starting point).
   `system/shed.nix` and `system/shed-hardware.nix` are a headless example.
2. Add it to `nixosConfigurations` in `flake.nix`:

   ```nix
   <name> = mkHost {
     modules = [ ./system ./system/<name>.nix ];
     home.imports = [ ./home ];        # ./home/tty.nix for a headless box
   };
   ```

3. Add the name to `CONFIGS` in the `Makefile`.
4. `git add` the new files: flakes only see tracked files.

`make deploy` picks up the new host by itself.

## When something breaks

Nix errors are long; read them from the bottom, where the cause usually is.

- **`error: attribute 'foo' missing`**: a package was renamed or removed from
  nixpkgs. `nix search nixpkgs <name>` finds the new name; removals usually
  print what replaced them.
- **`has an unfree license`**: add the derivation name to `allowUnfreePredicate`
  in `system/nixpkgs-config.nix`. The name isn't always the attribute;
  `nix eval nixpkgs#foo.name` tells you.
- **`marked as insecure`**: add it to `permittedInsecurePackages` in the same
  file. Those entries include the version, so a bump breaks them.
- **A user service misbehaving**: `systemctl --user status <name>`, then
  `journalctl --user -u <name> -f`.
- **Home Manager didn't apply** (NixOS): `journalctl -u home-manager-gdmsl.service`.
  Activation runs as one shell script, so one failing step skips everything
  after it.
- **An edit in `raw/` has no effect**: most of `raw/` is copied into the Nix
  store, so rebuild (kitty and some other programs also need a restart). Only
  `raw/cheats/` and `raw/hub/` are read from the checkout and change at once.

## Reading the Nix

The [Nix language tutorial](https://nix.dev/tutorials/nix-language) and the
[module system tutorial](https://nix.dev/tutorials/module-system/) cover what
these files use. Specific to this repo:

- Every module is merged into one configuration. Two modules setting the same
  option conflict unless one uses `lib.mkDefault` (yield) or `lib.mkForce`
  (win).
- `flake.lock` pins every input to a commit. Flakes only see git-tracked files,
  so a file that isn't `git add`ed looks missing.
- Config formats not worth expressing in Nix live in `raw/` and are linked into
  place.

## Layout

```
flake.nix                 inputs, hosts, profiles, deploy nodes, templates
Makefile                  build a host, deploy it over SSH
system/
  default.nix             shared by all hosts: user, networking, services, fonts
  nixpkgs-config.nix      unfree and insecure allowlist
  hardware.nix            yara
  nomad.nix               portable SSD: GRUB, initrd drivers, swap
  disko-nomad.nix         portable SSD: partitions, LUKS, subvolumes
  shed.nix                shed: sessions, wall screen, power
  shed-hardware.nix       shed: disks and boot drivers
  aptos.nix               Aptos font, from a file in third-party/
  toshiba-mono.nix        office copier driver
  ca.pem                  extra trusted CA
home/
  common.nix              shared by every host and profile
  default.nix             desktop profile
  tty.nix                 headless profile
  packages.nix            desktop packages
  scripts.nix             scripts installed to ~/.local/bin
  services.nix            systemd user services and timers
  personal-vault.nix      unlock-personal / lock-personal
  personal-wrappers.nix   claude-personal, codex-personal, fj, ...
  _require-vault.nix      guard for commands that need ~/Personal
  shell/                  fish (primary), bash, zsh, starship, atuin, direnv, navi
                          _aliases.nix is shared by the three shells
  terminal/               kitty, tmux, zellij
  editor/                 Neovim (nvf), Neovide
  desktop/                niri, Hyprland, portals, GTK, Qt, Noctalia, kanshi,
                          Luciole, launchers
  pkgs/                   small local packages
  *.nix                   one file per program or concern (git, ssh, mail, ...)
raw/                      config files, scripts and cheatsheets used as they are
templates/                `nix flake init -t` project templates
third-party/              files that can't be redistributed
docs/                     per-host guides
```

## What I use

- **OS** NixOS, flakes
- **Compositors** niri (scrolling tiling), Hyprland (dynamic tiling)
- **Desktop shell** Noctalia: bar, notifications, clipboard history
- **Terminal** kitty, FiraCode Nerd Font
- **Shell** fish, with bash and zsh as fallbacks
- **Editor** Neovim via nvf
- **Prompt** Starship
- **Browser** Firefox
- **Files** Yazi in the terminal, Luciole for a GUI (Nautilus as fallback)
- **Launchers** Vicinae, Anyrun
- **Theme** Colloid (GTK and icons), One Dark in the terminal and editor
