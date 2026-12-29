# shed — the always-on agent box

A ThinkBook 14s Yoga that stays on around the clock and runs Claude Code
sessions in tmux. You work on it over SSH; its touchscreen, folded into tablet
mode and hung on the wall, shows the sessions but takes no input.

Host config is in `system/shed.nix`, disks and boot drivers in
`system/shed-hardware.nix`. The user environment is the headless profile,
`home/tty.nix`.

## Working on it

```bash
ssh -t shed tmux new -A -s work     # attach to the work session (or create it)
mosh shed -- tmux new -A -s work    # same, over a flaky connection
```

The `work` session is started at boot by the `tmux-work` user service, so it's
there even if nobody has logged in. Open one tmux window per Claude session.

The wall screen is `tmux attach -r -t work` in a full-screen terminal: it
follows whichever window is active and ignores the keyboard and touch.
Ctrl+Alt+F2 gives a local login if you need one.

## Installing

1. Boot it from the nomad SSD (or any NixOS installer). Before installing, check
   that the touchscreen works and that folding it into tablet mode turns the
   keyboard off (`libinput debug-events` shows a switch event).
2. Install NixOS with the graphical installer, with disk encryption and swap
   turned on, and reboot into it.
3. Clone this repo to `~/dotfiles` and update the UUIDs in
   `system/shed-hardware.nix` from `nixos-generate-config --show-hardware-config`.
   That output leaves out the LUKS device behind swap; the installer writes it to
   `/etc/nixos/configuration.nix`.
4. Copy the Aptos zip into `third-party/` and add it to the store, or the build
   fails (see `third-party/README.md`):

   ```bash
   third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
   ```

5. Apply the config and reboot:

   ```bash
   sudo nixos-rebuild boot --flake ~/dotfiles#shed
   ```

6. After the reboot: `sudo tailscale up`, then log in to Claude Code once
   inside the `work` session.

## Rebuilding

```bash
sudo nixos-rebuild switch --flake ~/dotfiles#shed
# or from another machine
nixos-rebuild switch --flake ~/dotfiles#shed --target-host shed --sudo
```

A rebuild leaves the tmux server running, even when the service changed, so
sessions survive it. Run `systemctl --user restart tmux-work` to pick up a new
tmux, which ends every session inside.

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
