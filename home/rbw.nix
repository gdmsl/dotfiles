# rbw, a command-line client for Bitwarden / Vaultwarden. Two commands:
#
#   rbw    — work, vault.qperfect.io
#   rbwp   — personal, vault.home.arpa. The same program on rbw's `personal`
#            profile, with everything it stores inside the encrypted ~/Personal,
#            so it only runs while that is unlocked.
#
# They share no state: each has its own login, cache, agent and master
# password prompt. On a new machine run `rbw login`, then `rbw sync`.
#
# The config is a read-only link into the Nix store, so `rbw config set` fails:
# edit `settings` below and rebuild.
#
# rbw keeps its files in ~/.config/rbw, ~/.cache/rbw (the synced vault: entries
# encrypted, API tokens not) and ~/.local/share/rbw (device id, agent logs). For
# `rbwp` they are called `rbw-personal` and link into ~/Personal. Its agent keeps
# its log files open there, which would make the vault busy, so `lock-personal`
# stops it before unmounting.

{
  config,
  pkgs,
  lib,
  ...
}:

let
  requireVault = import ./_require-vault.nix { inherit pkgs; };

  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Personal/${path}";

  # Same timeouts and pinentry as the work vault, on another account.
  personalConfig = (pkgs.formats.json { }).generate "rbw-personal-config.json" (
    lib.filterAttrs (_: v: v != null) (
      config.programs.rbw.settings
      // {
        email = "guido.masella@gmail.com";
        # `.home.arpa` is the domain RFC 8375 sets aside for home networks, so
        # the name only resolves on the LAN: away from home `rbwp sync` fails,
        # while `rbwp get` keeps answering out of the cache.
        base_url = "https://vault.home.arpa/";
        sso_id = null; # signs in with the master password alone
      }
    )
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
      ${requireVault "rbwp"}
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

      # Both in seconds.
      lock_timeout = 3600;
      sync_interval = 3600;

      # The dialog that asks for the master password. Qt, because qt6ct and
      # Kvantum already theme it — see desktop/qt.nix. mkDefault leaves it
      # overridable, which tty.nix does.
      pinentry = lib.mkDefault pkgs.pinentry-qt;
    };
  };

  # ── Fish abbreviations ──────────────────────────────────────────────────
  # `command` limits each one to arguments of rbw and rbwp, so a plain `ls`
  # still reaches the eza alias. Bash and zsh have no equivalent.
  #
  # The id comes first because it's the only thing `rbw get` accepts that always
  # matches a single entry. rbw separates fields with tabs; `column` turns them
  # into a table.
  programs.fish.shellAbbrs = {
    rbw-search = {
      name = "search";
      command = [
        "rbw"
        "rbwp"
      ];
      # The cursor lands on the %, where the search term goes.
      setCursor = true;
      expansion = "search --fields id,name,user % | column -ts \\t -N ID,NAME,USER";
    };

    rbw-ls = {
      name = "ls";
      command = [
        "rbw"
        "rbwp"
      ];
      expansion = "ls --fields id,name,user,folder | column -ts \\t -N ID,NAME,USER,FOLDER";
    };
  };
}
