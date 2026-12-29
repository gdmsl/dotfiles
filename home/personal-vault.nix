# unlock-personal / lock-personal, the commands that mount the encrypted
# ~/Personal. Everything else in this config only checks that it is a
# mountpoint, so machines can differ in how it gets mounted:
#
#   gocryptfs — a FUSE directory over ~/.personal-encrypted, unlocked on demand
#               without root.
#   system    — a btrfs subvolume mounted at boot (the portable SSD, where your
#               home is in the same encrypted container). Nothing to unlock.

{ config, lib, ... }:

let
  cfg = config.my.personalVault;

  # Mount, then start the services whose state lives inside the vault:
  # Syncthing's config directory is in there, and the ssh-agent socket is
  # restarted so it picks up keys from it. The headless profile has neither, so
  # there it only mounts.
  #
  # Locking also stops rbwp's agent (rbw.nix), whose log files are open in the
  # vault and would keep it busy.
  gocryptfsCommands = {
    unlock-personal =
      "gocryptfs ~/.personal-encrypted ~/Personal"
      + lib.optionalString config.services.syncthing.enable (
        " && systemctl --user start syncthing" + " && systemctl --user restart gcr-ssh-agent.socket"
      );
    lock-personal =
      lib.optionalString config.services.syncthing.enable "systemctl --user stop syncthing; "
      + "rbwp stop-agent; fusermount3 -u ~/Personal";
  };

  # Nothing to unlock: the container is already open, because the home
  # directory is inside it too. Closing it would pull the running session's
  # home out from under it, and unmounting only ~/Personal wouldn't encrypt
  # anything. The commands still exist so the names work and the guard messages
  # elsewhere still make sense.
  systemCommands = {
    unlock-personal = "echo '~/Personal is mounted at boot on this host (carry/@personal) — nothing to unlock.'";
    lock-personal = "echo '~/Personal cannot be locked here: your home is in the same LUKS container.'";
  };

  commands = if cfg.backend == "system" then systemCommands else gocryptfsCommands;
in
{
  options.my.personalVault.backend = lib.mkOption {
    type = lib.types.enum [
      "gocryptfs"
      "system"
    ];
    default = "gocryptfs";
    description = ''
      How ~/Personal is encrypted on this machine. Selects which
      unlock-personal / lock-personal commands get installed.
    '';
  };

  config = {
    # Abbreviations in fish, so the real command is visible before it runs.
    programs.fish.shellAbbrs = commands;
    programs.bash.shellAliases = commands;
    programs.zsh.shellAliases = commands;
  };
}
