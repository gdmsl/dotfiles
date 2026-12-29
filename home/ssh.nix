# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  ssh.nix — SSH client settings shared by every host                         ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Only general settings live here, because this repo is public. Host entries go
# in two folders that aren't in it:
#
#   ~/.ssh/config.d/            work, readable while ~/Personal is locked
#   ~/Personal/.ssh/config.d/   everything else
#
# ssh skips an Include that matches nothing, so a locked vault only hides the
# personal entries.
#
# Each machine has its own keys, called id_rsa and id_mldsa44_ed25519
# everywhere. ssh tries those names by default, so only hosts that need another
# key have to name one.

{ ... }:

{
  # ssh uses the first value it finds for an option, so the includes come first
  # and `Host *` last.
  home.file.".ssh/config".text = ''
    Include config.d/*
    Include ~/Personal/.ssh/config.d/*

    Host localhost
        UserKnownHostsFile /dev/null
        StrictHostKeyChecking no

    Host *
        # Without this ssh offers every key in the agent, and servers hang up
        # after about six.
        IdentitiesOnly yes
        ServerAliveInterval 60
        ControlMaster auto
        ControlPath ~/.ssh/%r@%h:%p.sock
        ControlPersist 10m
  '';
}
