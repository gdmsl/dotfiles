# Shell guard for commands that keep their state in ~/Personal. While the vault
# is locked that path is an empty directory: writing there would leave
# unencrypted files that disappear behind the mount at the next unlock.
#
#   requireVault = import ./_require-vault.nix { inherit pkgs; };

{ pkgs }:

cmd: ''
  ${pkgs.util-linux}/bin/mountpoint -q "$HOME/Personal" || {
    echo "${cmd}: ~/Personal is locked — run 'unlock-personal' first." >&2
    exit 1
  }
''
