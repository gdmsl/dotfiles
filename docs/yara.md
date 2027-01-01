# yara — the ThinkPad

The main machine: ThinkPad E14 Gen 7 (AMD), full desktop, encrypted root.

Host and hardware config is in `system/hardware.nix`; what all hosts share is in
`system/default.nix`. The user environment is `home/default.nix` plus
`home/mail.nix` and `home/ciel.nix`.

## Everyday use

```bash
sudo nixos-rebuild switch --flake ~/dotfiles#yara   # apply system + user config
sudo nixos-rebuild build  --flake ~/dotfiles#yara   # build only, change nothing
```

Updating inputs:

```bash
nix flake update                                   # everything
nix flake update nixpkgs                           # one input
sudo nixos-rebuild switch --flake ~/dotfiles#yara
```

Going back:

```bash
nixos-rebuild list-generations
sudo nixos-rebuild switch --rollback
```

Old generations are also in the boot menu, which is the way out if a rebuild
leaves the machine unable to start.

## The encrypted vault

`~/Personal` is a gocryptfs vault (`~/.personal-encrypted`) holding documents,
pictures, personal keys and the personal AI CLI configs. It isn't mounted at login:

```bash
unlock-personal      # mount it, start Syncthing, reload the SSH agent
lock-personal        # stop Syncthing and the rbwp agent, and unmount
```

Quite a few things depend on it being mounted. XDG Documents and Pictures point
inside it, Syncthing and ciel only run while it is mounted, personal mail syncs
only then, and `rbwp`, `fj` and the `-personal` wrappers refuse to run rather
than write unencrypted files into the empty mountpoint.

`claude-personal`, `codex-personal`, `ant-personal`, `antigravity-personal` and
the "Firefox Personal" launcher keep their accounts and history in the vault,
separate from `claude`, `codex`, `ant`, `agy` and the normal Firefox.

## After a fresh install

Things that need doing once, by hand. The rebuild itself needs SSH access to the
homelab Forgejo for the `hub`, `ciel` and `deskfolk` inputs.

**The Aptos font** isn't redistributable, so Nix can't fetch it. Put the zip in
`third-party/` (see [its README](../third-party/README.md)) and add it to the
store:

```bash
third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
```

This is also needed if garbage collection ever removes it.

**Fingerprint reader:**

```bash
fprintd-enroll       # touch and lift repeatedly
fprintd-verify
```

That covers sudo and the login screen. hyprlock uses its own fingerprint
support, so there the sensor and password field work at the same time.

**Graphics tablet:** plug it in, run `otd-gui`, set the display and area on the
Output tab and the buttons on Bindings, then save presets (Presets → Save As)
named e.g. `laptop` and `external`. `Mod+Alt+T` (niri) or `tablet-preset`
switches between them. `otd
detect` confirms the tablet is seen.

**Password store:**

```bash
gpg --full-generate-key
pass init <key-id>
```

**VPNs and accounts:**

```bash
sudo tailscale up
netbird up                  # company VPN
rbw login && rbw sync       # work vault
rbwp login && rbwp sync     # personal vault: unlock ~/Personal first, on the LAN
```

SSH keys and host entries are in [ssh.md](ssh.md). Mail has its own one-time
setup, described at the top of [`home/mail.nix`](../home/mail.nix).

## Hardware notes

**Bluetooth after suspend** — the adapter re-enumerates and its firmware
sometimes wedges, so waking up reloads the driver and restarts bluetoothd. That's
automatic (`powerManagement.resumeCommands`). If a device still won't connect,
`systemctl restart bluetooth` is the manual version.

Leave `KernelExperimental` off in the BlueZ settings. It enables LE Audio, which
this adapter can't fully support; the symptom is `bap_detached: Unable to find
bap session` at every shutdown.

**Lid and power button** suspend, then hibernate after 12 hours — or sooner if
the battery won't last that long.

**Suspending with the portable SSD attached** is worth avoiding. USB devices
re-enumerate on resume and the encrypted containers won't survive it cleanly.

## When something's wrong

The [troubleshooting section of the README](../README.md#when-something-breaks)
covers the recurring Nix errors, user services and Home Manager activation.

Two specific to this machine:

**A user service isn't running.** Most of them are tied to the graphical
session, so they won't start over plain SSH:

```bash
systemctl --user status noctalia-shell
journalctl --user -u noctalia-shell -f
```

**Theme changes not applying.** Running a GUI theme switcher like `nwg-look`
writes the same files Home Manager manages. The `force` flags in
`home/desktop/gtk.nix` reclaim them on the next rebuild, so just rebuild — but
don't expect that tool's changes to stick.
