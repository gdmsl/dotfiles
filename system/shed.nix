# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  shed.nix — Host config for the shed (ThinkBook 14s Yoga)                   ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# An always-on box for long-running Claude Code sessions. You work on it over
# SSH; its own touchscreen hangs on the wall and only shows what's going on.
#
#   - tmux keeps a session called "work" running from boot, with or without
#     anyone logged in. Attach with `ssh -t shed tmux new -A -s work`.
#   - The screen shows that session read-only: greetd starts cage (a kiosk
#     compositor) with one foot terminal running `tmux attach -r`. A keyboard
#     or touch on the device can't type into it.
#   - It never sleeps, and the lid and power button do nothing.
#
# Disks and boot drivers are in ./shed-hardware.nix. system/default.nix is
# shared with yara and nomad; what doesn't fit here is switched off at the
# bottom, the same way nomad.nix does it.

{ config, lib, pkgs, ... }:

let
  # The same tmux as the user's, so client and server always speak the same
  # protocol version.
  tmux = config.home-manager.users.gdmsl.programs.tmux.package;

  # tmux starts as a user service and may not be up yet when the screen is.
  # TMUX_TMPDIR matches what home-manager sets in login shells (secureSocket),
  # or the screen and your SSH sessions would each find a different server.
  wall = pkgs.writeShellScript "shed-wall" ''
    export TMUX_TMPDIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    until ${tmux}/bin/tmux has-session -t work 2>/dev/null; do sleep 2; done
    exec ${tmux}/bin/tmux attach-session -r -t work
  '';
in
{
  networking.hostName = "shed";

  # ── Sessions ────────────────────────────────────────────────────────────
  # Lingering starts the user's systemd manager at boot instead of at login,
  # so the tmux service below runs without anyone logged in.
  users.users.gdmsl.linger = true;

  home-manager.users.gdmsl.systemd.user.services.tmux-work = {
    Unit = {
      Description = "tmux server with the work session";
      # Otherwise a rebuild that changes this unit (a tmux update is enough)
      # restarts it and kills every session inside.
      X-SwitchMethod = "keep-old";
    };
    Service = {
      Type = "forking";
      ExecStart = "${tmux}/bin/tmux new-session -d -s work";
      ExecStop = "${tmux}/bin/tmux kill-server";
      # %t is the user's runtime dir; see the TMUX_TMPDIR note on `wall`.
      Environment = "TMUX_TMPDIR=%t";
      # Closing the last window ends the server; start a fresh "work" session.
      Restart = "always";
    };
    Install.WantedBy = [ "default.target" ];
  };

  # ── Screen ──────────────────────────────────────────────────────────────
  # greetd runs this instead of the login prompt and starts it again whenever
  # it exits. No login happens; the session is just a process owned by gdmsl.
  # -s keeps Ctrl+Alt+F<n> working, so a local console is still reachable.
  services.greetd.settings.default_session = lib.mkForce {
    command = "${pkgs.cage}/bin/cage -s -- ${pkgs.foot}/bin/foot -o font=monospace:size=14 ${wall}";
    user = "gdmsl";
  };

  # ── Power ───────────────────────────────────────────────────────────────
  # Folded into tablet mode some Yogas report the lid as closed, so the lid
  # switch has to be ignored too. A long press still powers off.
  services.logind.settings.Login = {
    HandleLidSwitch = lib.mkForce "ignore";
    HandleLidSwitchExternalPower = lib.mkForce "ignore";
    HandleLidSwitchDocked = lib.mkForce "ignore";
    HandlePowerKey = lib.mkForce "ignore";
    HandlePowerKeyLongPress = "poweroff";
  };

  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # Always on the charger, so hold the battery at ~60% to keep it from
  # wearing out or swelling. Ideapad-family firmware calls this conservation
  # mode; the glob matches whatever ACPI id the driver bound to.
  systemd.tmpfiles.rules = [
    "w /sys/bus/platform/drivers/ideapad_acpi/*/conservation_mode - - - - 1"
  ];

  # ── Turning off what doesn't belong here ────────────────────────────────
  # Fingerprint reader and local LLMs are yara's.
  services.fprintd.enable = lib.mkForce false;
  services.ollama.enable = lib.mkForce false;

  # Set to the release this was installed with, overriding the shared value.
  # It picks defaults for stateful services; leave it alone once installed.
  system.stateVersion = lib.mkForce "26.11";
}
