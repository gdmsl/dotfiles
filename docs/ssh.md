# SSH — keys and host config

Every machine makes its own keys and never shares them. If one is lost, delete
its public keys from the services and the other machines keep working.

## Keys

| File | Type | Used for |
|---|---|---|
| `id_mldsa44_ed25519` | post-quantum hybrid | everything that accepts it, including these machines |
| `id_rsa` | RSA 4096 | personal services that don't accept it yet, such as GitHub |
| `id_rsa.qperfect` | RSA 4096 | work |

There are no plain Ed25519 keys. The hybrid type needs OpenSSH 10.6 on both ends.

ssh tries the first two names by default, so they need no config. The comment
says which machine a key belongs to: `gdmsl-<machine>`, plus `-rsa` or
`-qperfect-rsa`.

Personal keys live in `~/Personal/.ssh`, and Home Manager links them into
`~/.ssh`, where the ssh-agent looks for them. The links come with the desktop
profile (yara, nomad, `gdmsl`), which also links
`id_rsa.forstrasbourgsake`. The work key is a real file in
`~/.ssh`, so it works while the vault is locked. Passphrases are in the
password managers: `rbwp` for personal keys, `rbw` for the work one.

shed is the exception. It has to work unattended, so its keys have no passphrase
and sit directly in `~/.ssh`. Don't authorize them on other machines.

## Config

| File | Contains | Comes from |
|---|---|---|
| `~/.ssh/config` | general settings | `home/ssh.nix` (NixOS hosts and `gdmsl`) |
| `~/.ssh/config.d/` | work hosts | private `ssh-config` repo on the work GitLab |
| `~/Personal/.ssh/config.d/` | all other hosts | private `ssh-config` repo on Forgejo |

This repo is public, so host entries belong in the other two. Changes there apply
to the next connection, without a rebuild. ssh reads every file in both folders
as config, so don't put a README in them.

Nothing pulls these repos automatically:

```bash
git -C ~/.ssh/config.d pull
git -C ~/Personal/.ssh/config.d pull
```

## Setting up a machine

1. Unlock `~/Personal`, then create the keys. Skip the last one if the machine
   isn't used for work. On shed, create them in `~/.ssh` without a passphrase.

   ```bash
   mkdir -p -m 700 ~/.ssh ~/Personal/.ssh
   ssh-keygen -t mldsa44-ed25519 -a 100 -C gdmsl-<machine> -f ~/Personal/.ssh/id_mldsa44_ed25519
   ssh-keygen -t rsa -b 4096 -a 100 -C gdmsl-<machine>-rsa -f ~/Personal/.ssh/id_rsa
   ssh-keygen -t rsa -b 4096 -a 100 -C gdmsl-<machine>-qperfect-rsa -f ~/.ssh/id_rsa.qperfect
   ```

2. Register the `.pub` files with the services. To log in to the other machines
   from this one, add its `id_mldsa44_ed25519.pub` to `authorizedKeys.keys` in
   `system/default.nix` and rebuild them.

3. Rebuild this machine. Home Manager stops if `~/.ssh/config` or one of the
   linked keys is already a symlink it didn't create; remove the link first. A
   regular file in one of those places is renamed to `*.hm-backup` on NixOS.

4. Clone the host entries. The target folders have to be missing or empty.

   ```bash
   git clone <forgejo>/ssh-config.git ~/Personal/.ssh/config.d
   git clone <work gitlab>/ssh-config.git ~/.ssh/config.d
   ```

## Replacing a key

Register the new key, test it, then remove the old one everywhere it was
accepted. Until then the old key still opens the door.

A connection that's already open is reused, which hides a broken key. This opens
a new one with only the key being tested:

```bash
ssh -F /dev/null -o IdentitiesOnly=yes -i ~/.ssh/<key> <user>@<host>
```

Test machines on the tailnet by their LAN address. Where Tailscale SSH is on, the
tailnet name logs in without using a key.

## Agent forwarding

It's off. While connected, root on the other end can use every key in a
forwarded agent. To go through a server use `ssh -J <server> <target>`, and to
pull a repo on one give it a read-only deploy key.
