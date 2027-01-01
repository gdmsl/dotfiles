# Host config for the shed (ThinkBook 14s Yoga).
#
# An always-on box for long-running Claude Code sessions. You work on it over
# SSH; its own touchscreen hangs on the wall and shows who is at work.
#
#   - zellij keeps a session called "work" running from boot, with or without
#     anyone logged in. Attach with `ssh -t shed zellij attach -c work`.
#   - The screen shows Deskfolk's overview: greetd starts cage (a kiosk
#     compositor) with the game in it. A touch lets you walk around, but
#     nothing can be done to an agent from there.
#   - It never sleeps, and the lid and power button do nothing.
#
# Disks and boot drivers are in ./shed-hardware.nix. system/default.nix is
# shared with yara and nomad; what doesn't fit here is overridden with mkForce.

{
  config,
  lib,
  pkgs,
  ...
}:

let
  # The same zellij as the user's, so client and server always speak the same
  # protocol version.
  zellij = "${config.home-manager.users.gdmsl.programs.zellij.package}/bin/zellij";

  # Runs inside cage. The game looks for claude, codex and tailscale in PATH,
  # and greetd starts with a short one.
  wall = pkgs.writeShellScript "shed-wall" ''
    export PATH=/etc/profiles/per-user/gdmsl/bin:/run/current-system/sw/bin
    export SDL_VIDEODRIVER=x11 # the game can hang on Wayland when cage goes away
    # Without the service the game starts a node of its own, and that one would
    # keep the service out for as long as the screen runs.
    systemctl --user start deskfolk-node
    exec ${config.home-manager.users.gdmsl.services.deskfolk.package}/bin/deskfolk --overview
  '';
in
{
  networking.hostName = "shed";

  # ── Sessions ────────────────────────────────────────────────────────────
  # Lingering starts the user's systemd manager at boot instead of at login,
  # so the zellij service below runs without anyone logged in.
  users.users.gdmsl.linger = true;

  home-manager.users.gdmsl = {
    # The first to look after the grounds that all machines share.
    services.deskfolk.alwaysOn = true;

    systemd.user.services.zellij-work = {
      Unit = {
        Description = "zellij server with the work session";
        # Otherwise a rebuild that changes this unit (a zellij update is enough)
        # restarts it and kills everything inside.
        X-SwitchMethod = "keep-old";
      };
      Service = {
        Type = "forking";
        # Nobody is there to close the popups when the session starts at boot.
        ExecStart = "${zellij} attach --create-background work options --show-release-notes false --show-startup-tips false";
        ExecStop = "-${zellij} kill-session work";
        # Panes inherit these, and a service has no terminal to get them from.
        Environment = [
          "TERM=xterm-256color"
          "COLORTERM=truecolor"
        ];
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
  # it exits, also after an error. No login happens; the session is just a
  # process owned by gdmsl. -s keeps Ctrl+Alt+F<n> working, so a local console is
  # still reachable. Its output is in `journalctl -t shed-wall`.
  services.greetd.settings.default_session = lib.mkForce {
    command = "${pkgs.systemd}/bin/systemd-cat -t shed-wall ${pkgs.cage}/bin/cage -s -- ${wall}";
    user = "gdmsl";
  };
  # The command above contains the store path of the game, so a new version
  # changes this unit. NixOS would still leave it running, because on a desktop a
  # restart ends the session of whoever is logged in. Here it only runs the wall.
  systemd.services.greetd.restartIfChanged = lib.mkForce true;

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

  # Prevents thermal throttling. Intel-only: it exits at once on yara's AMD CPU.
  services.thermald.enable = true;

  # Always on the charger, so hold the battery at ~60% to keep it from
  # wearing out or swelling. Ideapad-family firmware calls this conservation
  # mode; the glob matches whatever ACPI id the driver bound to.
  systemd.tmpfiles.rules = [
    "w /sys/bus/platform/drivers/ideapad_acpi/*/conservation_mode - - - - 1"
  ];

  # Picks defaults for stateful services. Leave it at the release this was
  # installed with.
  system.stateVersion = "26.11";
}
