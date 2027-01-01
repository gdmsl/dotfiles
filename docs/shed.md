# shed — the always-on agent box

A ThinkBook 14s Yoga that stays on around the clock and runs Claude Code
sessions in zellij. You work on it over SSH; its touchscreen, folded into tablet
mode and hung on the wall, shows who is at work.

Host config is in `system/shed.nix`, disks and boot drivers in
`system/shed-hardware.nix`. The user environment is the headless profile,
`home/tty.nix`, plus the SSH client config in `home/ssh.nix` and `agy` in
`home/antigravity.nix`.

## Working on it

```bash
ssh -t shed zellij attach -c work     # attach to the work session (or create it)
mosh shed -- zellij attach -c work    # same, over a flaky connection
```

The `work` session is started at boot by the `zellij-work` user service, so it's
there even if nobody has logged in. Open one zellij tab per Claude session:
Ctrl+t n opens a tab, Ctrl+t r renames it. Then, in the project directory:

```bash
claude             # work account
claude-personal    # personal account, needs the vault unlocked (see below)
```

`codex`, `ant` and `agy` (`antigravity-personal`) come in the same pairs, and so
do `rbw` and `rbwp`. `fj` is personal only. Each needs its own login once.

The personal agents are purple. `codex-personal` tints the terminal by itself;
in `claude-personal` and `antigravity-personal`, pick "Personal" once with
`/theme`.

Detach with Ctrl+o d. On shed Ctrl+q detaches too, instead of ending the session
and everything in it.

## The wall screen

It runs `deskfolk --overview`: a silent tour of the office, with an agent for
every Claude Code and Codex session, and what they write. Anyone in the room can
read that. A touch lets you walk around; after two minutes the tour goes on.
Nothing can be done to an agent from there.

greetd starts it again when it ends. `journalctl -t shed-wall` says why it did.
A rebuild leaves the running screen alone. To get a new version on it:
`sudo systemctl restart greetd`.
Ctrl+Alt+F2 gives a local login if you need one.

To see the offices of the other machines on it, connect them once: start
`deskfolk` on yara, then Esc, Shared world, Connect another machine, shed. Each
shows the others only its building, its people and the last part of folder names,
unless you allow more there. shed's side is on the command line:

```bash
deskfolk-node members                 # the machines it knows, and their rights here
deskfolk-node right yara 2            # lets yara also read what shed's agents write
systemctl --user status deskfolk-node
```

## Installing

1. Boot it from the nomad SSD (or any NixOS installer). Before installing, check
   that the touchscreen works and that folding it into tablet mode turns the
   keyboard off (`libinput debug-events` shows a switch event).
2. Install NixOS with the graphical installer, with disk encryption and swap
   turned on, and reboot into it.
3. Clone this repo to `~/dotfiles` (`nix-shell -p git` provides git on the
   fresh system) and update the UUIDs in
   `system/shed-hardware.nix` from `nixos-generate-config --show-hardware-config`.
   That output leaves out the LUKS device behind swap; the installer writes it to
   `/etc/nixos/configuration.nix`.
4. Copy the Aptos zip into `third-party/` and add it to the store, or the build
   fails (see `third-party/README.md`):

   ```bash
   third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
   ```

5. Apply the config and reboot. This fetches the `deskfolk` input from the
   homelab Forgejo, so the machine needs access to it. Without it, use
   `make deploy` from a machine that has it:

   ```bash
   sudo nixos-rebuild boot --flake ~/dotfiles#shed
   ```

6. After the reboot: `sudo tailscale up`, then log in to Claude Code once
   inside the `work` session.

## The encrypted vault

`~/Personal` is a gocryptfs vault of its own, separate from yara's and not
synced with it. Create it once, while `~/Personal` is empty:

```bash
mkdir -p ~/.personal-encrypted ~/Personal
gocryptfs -init ~/.personal-encrypted     # prints a master key, save it elsewhere
```

After every boot, unlock it before starting work that needs it:

```bash
unlock-personal
lock-personal
```

It stays mounted after you disconnect. While it's mounted, anything running as
gdmsl can read it, the coding agents included.

## Rebuilding

```bash
sudo nixos-rebuild switch --flake ~/dotfiles#shed
```

Or from another machine, once shed has been rebuilt from this repo the first
time (that's what turns on its SSH server):

```bash
make deploy shed                       # reaches it by name
make deploy shed HOST=192.168.1.50     # or at any SSH host: IP, hostname, alias
```

It asks for gdmsl's sudo password on shed, builds there and activates. If shed
can't be reached afterwards, or a service fails to start, it goes back to the
previous config by itself. The working tree is deployed as it is, including
uncommitted changes to tracked files.

A rebuild leaves the zellij server running, even when the service changed, so
sessions survive it. Run `systemctl --user restart zellij-work` to pick up a new
zellij, which ends every session inside.

## Power

The disk is encrypted, so every boot waits for the passphrase at the keyboard.
After a reboot or a power cut, shed isn't reachable over SSH until someone types
it.

The lid and power button do nothing (a long press still powers off), and
sleep and hibernation are disabled. The battery is held at about 60% through
the firmware's conservation mode; check it with

```bash
cat /sys/bus/platform/drivers/ideapad_acpi/*/conservation_mode   # 1 = on
```
