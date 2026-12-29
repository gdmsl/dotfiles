# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  rbw.nix — rbw, a command-line client for Bitwarden / Vaultwarden           ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Two vaults, two commands:
#
#   rbw    — work, vault.qperfect.io
#   rbwp   — personal, vault.home.arpa. The same program on rbw's `personal`
#            profile, with everything it stores inside the encrypted ~/Personal,
#            so it only runs while that is unlocked.
#
# They share no state: each has its own login, cache, agent and master
# password prompt. Everything below about `rbw` holds for `rbwp` too.
#
# Two binaries come out of the package. `rbw` is the command you type; `rbw-agent` is
# a daemon it starts on demand, which holds the decrypted vault key in memory
# so the master password is asked for once rather than on every lookup.
#
# First run, in this order:
#
#   rbw login    — asks for the master password, registers this machine
#   rbw sync     — downloads the vault into the local cache
#
# Then, day to day:
#
#   rbw ls               — list entry names
#   rbw get <name>       — print one password to stdout
#   rbw get <name> --full  — same, plus the entry's notes
#   rbw search <term>    — find entries when you don't recall the exact name
#   rbw add <name>       — opens $EDITOR; first line is the password, the rest
#                          becomes the note
#   rbw lock             — forget the key now instead of waiting for the timeout
#
# Where the state lives:
#
#   ~/.config/rbw/config.json   rendered by Home Manager from the `settings`
#                               block below, so it is a read-only symlink into
#                               the Nix store. `rbw config set …` therefore
#                               fails — edit this file and rebuild instead.
#
#   ~/.cache/rbw/               the synced vault, one file per server+account.
#                               Entries sit in there as Bitwarden
#                               cipherstrings and are decrypted on read; the
#                               API tokens beside them are not. `rbw purge`
#                               stops the agent and deletes this.
#
#   ~/.local/share/rbw/         this machine's device id, written once by
#                               `rbw login`, plus the agent's log files.
#
#   $XDG_RUNTIME_DIR/rbw/       the agent's socket and pidfile. That is a
#                               tmpfs, so rebooting drops them along with the
#                               decrypted key the agent was holding. The
#                               registration and the synced vault above are on
#                               disk and survive, so what a reboot costs is
#                               one master password prompt on next use, not
#                               another `rbw login`.
#
# rbw creates all three of those directories 0700 itself.
#
# For `rbwp` the same directories are called `rbw-personal`, and the three on
# disk are links to .config/rbw, .cache/rbw and .local/share/rbw in ~/Personal.
# Its agent keeps its log files open in there, which would make the vault busy,
# so `lock-personal` stops it before unmounting.

{ config, pkgs, lib, ... }:

let
  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Personal/${path}";

  # Same timeouts and pinentry as the work vault, on another account.
  personalConfig = (pkgs.formats.json { }).generate "rbw-personal-config.json" (
    lib.filterAttrs (_: v: v != null) (config.programs.rbw.settings // {
      email = "guido.masella@gmail.com";
      # `.home.arpa` is the domain RFC 8375 sets aside for home networks, so
      # the name only resolves on the LAN: away from home `rbwp sync` fails,
      # while `rbwp get` keeps answering out of the cache.
      base_url = "https://vault.home.arpa/";
      sso_id = null; # signs in with the master password alone
    })
  );
in
{
  # Links rather than XDG_*_HOME overrides in the wrapper: rbw hands its
  # environment to $EDITOR, which would then look for its config in ~/Personal.
  home.file = {
    ".config/rbw-personal".source = link ".config/rbw";
    ".cache/rbw-personal".source = link ".cache/rbw";
    ".local/share/rbw-personal".source = link ".local/share/rbw";
  };

  home.packages = [
    (pkgs.writeShellScriptBin "rbwp" ''
      ${pkgs.util-linux}/bin/mountpoint -q "$HOME/Personal" || {
        echo "rbwp: ~/Personal is locked — run 'unlock-personal' first." >&2
        exit 1
      }
      # Home Manager can't write into a locked vault, so the config is linked
      # in here. The directories don't exist on a fresh vault.
      mkdir -p "$HOME/Personal/.config/rbw" "$HOME/Personal/.cache/rbw" "$HOME/Personal/.local/share/rbw" || exit 1
      ln -sfn ${personalConfig} "$HOME/Personal/.config/rbw/config.json" || exit 1
      export RBW_PROFILE=personal
      exec ${config.programs.rbw.package}/bin/rbw "$@"
    '')
  ];

  programs.rbw = {
    enable = true;

    settings = {
      email = "guido.masella@qperfect.io";
      base_url = "https://vault.qperfect.io/";

      # The server only accepts SSO sign-in, so `rbw login` opens the browser
      # as well as asking for the master password. This id is Vaultwarden's
      # fixed placeholder: it has a single SSO provider and nothing to look up.
      sso_id = "00000000-01DC-01DC-01DC-000000000000";

      # Seconds the agent holds the key before asking again, and seconds
      # between background syncs. Both are rbw's own defaults, spelled out
      # here because they're the two knobs worth reaching for.
      lock_timeout = 3600;
      sync_interval = 3600;

      # The dialog that asks for the master password. Qt, because qt6ct and
      # Kvantum already theme it — see desktop/qt.nix. mkDefault leaves it
      # overridable, which tty.nix does.
      pinentry = lib.mkDefault pkgs.pinentry-qt;
    };
  };

  # ── Fish abbreviations ──────────────────────────────────────────────────
  # `command` is what scopes these to a subcommand: fish expands the word only
  # where it sits as an argument to rbw or rbwp, so typing plain `ls` still
  # reaches the eza alias in shell/_aliases.nix. The attribute name is just a
  # Nix key — `name` is the word you actually type.
  #
  # Abbreviations rather than aliases, as everywhere else in this config, so
  # the flags land on the command line before it runs and a one-off variation
  # is an edit away rather than a different command. Fish only: scoping an
  # expansion to one command has no bash or zsh equivalent.
  #
  # Both expansions lead with the id. `rbw get` takes a name, a URI or an id
  # as its first argument and works out which by trying to parse it, and the
  # id is the only one of the three guaranteed to hit a single entry — so
  # printing it means every ambiguous result carries its own fix. Leading with
  # it also puts the thing to copy in the same place on every line.
  #
  # rbw separates fields with bare tabs, so `column` lays them out as a table
  # and adds the header.
  programs.fish.shellAbbrs = {
    # `--fields` defaults to name alone, which is exactly the half that isn't
    # unique when two entries share it. The username comes along because it is
    # what `rbw get <name> <user>` takes to disambiguate by hand.
    rbw-search = {
      name = "search";
      command = [ "rbw" "rbwp" ];
      # The cursor lands on the %, where the search term goes.
      setCursor = true;
      expansion = "search --fields id,name,user % | column -ts \\t -N ID,NAME,USER";
    };

    # Browsing the whole vault rather than looking one thing up, so the folder
    # earns its column here.
    rbw-ls = {
      name = "ls";
      command = [ "rbw" "rbwp" ];
      expansion = "ls --fields id,name,user,folder | column -ts \\t -N ID,NAME,USER,FOLDER";
    };
  };
}
