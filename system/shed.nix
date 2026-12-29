# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  shed.nix — Host config for the shed (ThinkBook 14s Yoga)                   ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# An always-on box for long-running Claude Code sessions. You work on it over
# SSH; its own touchscreen hangs on the wall and only shows what's going on.
#
#   - zellij keeps a session called "work" running from boot, with or without
#     anyone logged in. Attach with `ssh -t shed zellij attach -c work`.
#   - The screen shows that session read-only: greetd starts cage (a kiosk
#     compositor) with one foot terminal running `zellij watch`. A keyboard
#     or touch on the device can't type into it.
#   - It never sleeps, and the lid and power button do nothing.
#
# Disks and boot drivers are in ./shed-hardware.nix. system/default.nix is
# shared with yara and nomad; what doesn't fit here is switched off at the
# bottom, the same way nomad.nix does it.

{ config, lib, pkgs, ... }:

let
  # The same zellij as the user's, so client and server always speak the same
  # protocol version.
  zellij = "${config.home-manager.users.gdmsl.programs.zellij.package}/bin/zellij";

  # zellij starts as a user service and may not be up yet when the screen is.
  wall = pkgs.writeShellScript "shed-wall" ''
    until ${zellij} list-sessions --short 2>/dev/null | grep -qx work; do sleep 2; done
    exec ${zellij} watch work
  '';
in
{
  networking.hostName = "shed";

  # ── Sessions ────────────────────────────────────────────────────────────
  # Lingering starts the user's systemd manager at boot instead of at login,
  # so the zellij service below runs without anyone logged in.
  users.users.gdmsl.linger = true;

  home-manager.users.gdmsl = {
    systemd.user.services.zellij-work = {
      Unit = {
        Description = "zellij server with the work session";
        # Otherwise a rebuild that changes this unit (a zellij update is enough)
        # restarts it and kills everything inside.
        X-SwitchMethod = "keep-old";
      };
      Service = {
        Type = "forking";
        # The popups would sit on the wall screen, where nothing can close them.
        ExecStart = "${zellij} attach --create-background work options --show-release-notes false --show-startup-tips false";
        ExecStop = "-${zellij} kill-session work";
        # Panes inherit these, and a service has no terminal to get them from.
        Environment = [ "TERM=xterm-256color" "COLORTERM=truecolor" ];
        # Closing the last pane ends the server; start a fresh "work" session.
        Restart = "always";
      };
      Install.WantedBy = [ "default.target" ];
    };

    # Ctrl+q normally ends the session and everything running in it. Here it
    # only detaches.
    xdg.configFile."zellij/config.kdl".source = lib.mkForce (
      pkgs.writeText "zellij-config.kdl" (
        builtins.replaceStrings [ "Quit;" ] [ "Detach;" ] (builtins.readFile ../raw/zellij/config.kdl)
      )
    );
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
