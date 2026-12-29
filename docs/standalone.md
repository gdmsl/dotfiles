# Home Manager on its own

For machines whose system config you don't control: a work server, a shared box,
anything not running NixOS. Nix with flakes enabled is the only requirement (see
[the README](../README.md#on-another-system)).

| Profile | For | Includes |
|---|---|---|
| `gdmsl` | a machine with a desktop | `home/default.nix`, GUI apps included |
| `gdmsl-tty` | SSH-only boxes | shell, Neovim, git, tmux and zellij, coding agents, CLI tools |
| `gdmsl-cluster` | the work cluster | `gdmsl-tty`, with home in `/nfs-home/gdmsl` |

`gdmsl-tty` is `home/common.nix` plus a few hardware tools: no GUI apps, no user
services from `home/services.nix`, no SSH client config.

`gdmsl` builds the `hub` input, a private repo on the homelab Forgejo, so it
needs SSH access to it. The other two don't.

## First time

Without home-manager installed, straight from GitHub. `-b hm-backup` renames
existing files that are in the way, such as `~/.bashrc`, instead of stopping:

```bash
nix run github:nix-community/home-manager -- switch -b hm-backup \
    --flake github:gdmsl/dotfiles#gdmsl-tty
```

With a local clone, needed to edit anything. The navi cheats are also read from
`~/dotfiles`:

```bash
git clone https://github.com/gdmsl/dotfiles ~/dotfiles
nix run github:nix-community/home-manager -- switch -b hm-backup --flake ~/dotfiles#gdmsl-tty
```

Replace `gdmsl-tty` with the profile you want. After the first switch the
`home-manager` command is installed.

## Updating

```bash
cd ~/dotfiles
nix flake update
home-manager switch --flake .#gdmsl-tty
```

Rolling back:

```bash
home-manager generations
/nix/store/<hash>-home-manager-generation/activate
```

## Things that differ from a NixOS machine

**The username is assumed.** `home/common.nix` sets `home.username = "gdmsl"` and
`home.homeDirectory = "/home/gdmsl"`. Change them there if the account differs.
For a different home path only, add a profile in `flake.nix` the way
`gdmsl-cluster` does.

**Unfree and insecure packages** are allowed through
`system/nixpkgs-config.nix`, the same list the NixOS hosts use.

**No system-level packages.** Nothing in `system/` applies, gocryptfs included.

**`~/Personal` doesn't exist** unless you make it. `unlock-personal` mounts a
gocryptfs vault from `~/.personal-encrypted`, so install gocryptfs first (your
distribution's package, or `nix profile install nixpkgs#gocryptfs`):

```bash
mkdir -p ~/.personal-encrypted ~/Personal
gocryptfs -init ~/.personal-encrypted
unlock-personal
```

Until it's mounted, the `-personal` wrappers of the `gdmsl` profile and `rbwp`
refuse to start rather than write unencrypted files into the empty directory.

**Fish isn't your login shell** unless the system makes it one. Use
`chsh -s "$(which fish)"` if permitted (the path has to be listed in
`/etc/shells`), or start it from your existing shell's rc file.
