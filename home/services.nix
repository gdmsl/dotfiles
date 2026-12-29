# systemd user services: background daemons of the desktop session.

{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  systemd.user.services = {
    # ── Idle manager ──────────────────────────────────────────────────────
    # Dims, locks, blanks and suspends on inactivity. Configured in
    # raw/hypr/hypridle.conf.
    #
    # Locking is hypridle + hyprlock rather than noctalia's own, which is
    # disabled in desktop/noctalia.nix. hypridle registers a sleep inhibitor so
    # the screen locks before suspend rather than after waking.
    hypridle = {
      Unit = {
        Description = "Idle manager (dim, lock, DPMS, suspend)";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.hypridle}/bin/hypridle";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    # ── niri workspace auto-clean ─────────────────────────────────────────
    # niri keeps named workspaces around when they empty; this removes them so
    # they behave like the numbered ones. The script (home/scripts.nix) sits on
    # niri's event stream for as long as the session lasts.
    niri-workspace-autoclean = {
      Unit = {
        Description = "Remove empty named niri workspaces";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "%h/.local/bin/niri-workspace-autoclean";
        # always, not on-failure: when the event stream ends the script exits 0,
        # so on-failure would never restart it.
        Restart = "always";
        RestartSec = 2;
        # The stream can also stall while the process stays alive, which no
        # Restart policy catches. Recycling on a timer bounds how long that can
        # last, and each start re-sweeps existing workspaces anyway.
        RuntimeMaxSec = "15min";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    # ── Noctalia desktop shell ────────────────────────────────────────────
    noctalia-shell = {
      Unit = {
        Description = "Noctalia desktop shell";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${inputs.noctalia.packages.${system}.default}/bin/noctalia";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    # ── Auto-mount removable media ────────────────────────────────────────
    # Mounts USB drives as they appear, under /run/media/$USER. --tray adds an
    # icon for ejecting them.
    #
    # Worth stopping (`systemctl --user stop udiskie`) before partitioning a
    # disk by hand, or it will mount the new filesystems mid-job.
    udiskie = {
      Unit = {
        Description = "Auto-mount removable media";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.udiskie}/bin/udiskie --tray";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    # ── NetBird tray ──────────────────────────────────────────────────────
    # Status icon and connect/disconnect menu for the company VPN. The daemon
    # and this binary come from services.netbird in system/default.nix; the
    # system path is used because its wrapper points at the daemon's socket.
    # Started after noctalia so its tray is there to register with.
    netbird-ui = {
      Unit = {
        Description = "NetBird tray";
        PartOf = [ "graphical-session.target" ];
        After = [
          "graphical-session.target"
          "noctalia-shell.service"
        ];
        # Skips quietly on hosts without the system module (standalone HM).
        ConditionPathExists = "/run/current-system/sw/bin/netbird-ui";
      };
      Service = {
        ExecStart = "/run/current-system/sw/bin/netbird-ui";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    # ── Polkit agent ──────────────────────────────────────────────────────
    # Draws the "enter your password" dialog when something asks for privileges.
    # Without it running, those requests fail silently.
    # Not in home.packages, because the package's XDG autostart entry would start
    # a second agent and whichever registers last fails.
    polkit-gnome-agent = {
      Unit = {
        Description = "polkit-gnome-authentication-agent-1";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    # ── OneDrive sync ─────────────────────────────────────────────────────
    # Short scheduled syncs rather than `onedrive --monitor`. Continuous
    # bidirectional sync rewrites files while editors have them open, which
    # corrupted Logseq pages and churned LibreOffice lock files.
    #
    #   onedrive-sync         — syncs unconditionally. Runs at 04:00, or on
    #                           `systemctl --user start onedrive-sync`.
    #   onedrive-sync-ifidle  — same, but skipped while Logseq or LibreOffice is
    #                           open. Runs at :26 and :56.
    #
    # Both call ~/.local/bin/onedrive-sync, which is also fine to run by hand.
    # Timers activate them, so neither needs a WantedBy.
    onedrive-sync = {
      Unit = {
        Description = "OneDrive one-shot sync (forced)";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "%h/.local/bin/onedrive-sync";
        TimeoutStartSec = "1h";
      };
    };

    onedrive-sync-ifidle = {
      Unit = {
        Description = "OneDrive one-shot sync (skipped while an editor is open)";
      };
      Service = {
        Type = "oneshot";
        # A non-zero ExecCondition skips the run without marking it failed.
        ExecCondition = "%h/.local/bin/onedrive-sync-guard";
        ExecStart = "%h/.local/bin/onedrive-sync";
        TimeoutStartSec = "1h";
      };
    };

    # ── Podman weekly cleanup ─────────────────────────────────────────────
    # Reclaims space from stopped containers, dangling images, unused networks
    # and build cache. Started by its timer below, hence no WantedBy.
    #
    # Two flags left off on purpose: `--volumes` would delete named volumes
    # nothing currently references, including database data, and `-a` would
    # remove every unused image so the next start re-pulls everything. Pass
    # them by hand when that's what you want.
    podman-prune = {
      Unit = {
        Description = "Weekly Podman cleanup (stopped containers, dangling images, build cache)";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.podman}/bin/podman system prune -f";
      };
    };

    # ── Syncthing vault guard ─────────────────────────────────────────────
    # Watches ~/Personal and stops Syncthing when it's unmounted, so it isn't
    # syncing against a directory that has vanished.
    syncthing-vault-guard = {
      Unit = {
        Description = "Stop syncthing when gocryptfs vault is unmounted";
        BindsTo = [ "syncthing.service" ];
        After = [ "syncthing.service" ];
      };
      Service = {
        # The stop is part of ExecStart, not ExecStopPost: there it would also
        # run when syncthing itself stops, and each would wait for the other
        # until the 90 s timeout.
        ExecStart = "${pkgs.bash}/bin/bash -c 'while ${pkgs.util-linux}/bin/mountpoint -q %h/Personal; do sleep 5; done; exec ${pkgs.systemd}/bin/systemctl --user --no-block stop syncthing.service'";
      };
      Install = {
        WantedBy = [ "syncthing.service" ];
      };
    };
  };

  # ── Timers ──────────────────────────────────────────────────────────────
  systemd.user.timers.podman-prune = {
    Unit.Description = "Weekly Podman cleanup timer";
    Timer = {
      OnCalendar = "weekly";
      # Catch up after boot if the laptop was off.
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # At :26 and :56 — this lands in the short breaks of a
  # 25/5 pomodoro rhythm. Runs onedrive-sync-ifidle, which skips itself if a fast
  # editor (Logseq/LibreOffice) is open. Not Persistent: a slot missed while the
  # machine was off shouldn't stack up and fire mid-work on resume.
  systemd.user.timers.onedrive-sync-ifidle = {
    Unit.Description = "OneDrive sync at :26 and :56 past the hour (idle only)";
    Timer = {
      OnCalendar = "*:26,56";
      Persistent = false;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # Forced daily sync at 04:00, ignoring open editors, so there's always at least
  # one full reconciliation per day. Persistent so a night the laptop was off
  # still gets caught up on next boot.
  systemd.user.timers.onedrive-sync = {
    Unit.Description = "Daily forced OneDrive sync (04:00)";
    Timer = {
      OnCalendar = "*-*-* 04:00:00";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # ── Pueue: personal job queue ───────────────────────────────────────────
  # `pueue add -- <command>` queues a shell command. Jobs survive a full logout
  # only with lingering enabled (`loginctl enable-linger gdmsl`).
  services.pueue = {
    enable = true;
    settings = {
      # `pueue parallel N` changes it at runtime.
      daemon.default_parallel_tasks = 1;
    };
  };

  # ── Syncthing ───────────────────────────────────────────────────────────
  # Its config lives inside the encrypted vault.
  services.syncthing = {
    enable = true;
    extraOptions = [
      "--home=${config.home.homeDirectory}/Personal/.config/syncthing"
    ];
  };

  # Not started at login, when the vault may be locked: `unlock-personal` starts
  # it.
  systemd.user.services.syncthing = {
    Unit.ConditionPathIsMountPoint = "%h/Personal";
    Install.WantedBy = lib.mkForce [ ];
  };
}
