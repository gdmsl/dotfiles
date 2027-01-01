# Commands that keep their logins and history in the encrypted ~/Personal. Both
# profiles import this, so they exist on headless machines too. rbwp is in
# rbw.nix and antigravity-personal in antigravity.nix.

{ pkgs, ... }:

let
  requireVault = import ./_require-vault.nix { inherit pkgs; };
in
{
  home.file = {
    # ── Personal-account wrappers for the AI CLIs ─────────────────────────
    # Same binaries as the bare `claude` / `codex` / `ant` / `agy`, but with their
    # config inside ~/Personal. Bare command is the work account, `-personal` is
    # the personal one; they share no credentials or history and can run side by
    # side. Each needs its own login once.
    #
    # The personal ones are purple, to tell them apart. Claude and Antigravity
    # get a theme called "Personal", to pick once with /theme. Codex can't
    # recolor its interface, so its wrapper tints the terminal background.

    # These read their config directory from an environment variable, so
    # redirecting them is a one-liner.
    ".local/bin/claude-personal" = {
      executable = true;
      text = ''
        #!/bin/sh
        ${requireVault "claude-personal"}
        export CLAUDE_CONFIG_DIR="$HOME/Personal/.claude"
        # Separate mempalace store; its MCP server inherits this from claude.
        export MEMPALACE_PALACE_PATH="$HOME/Personal/.mempalace/palace"
        mkdir -p "$CLAUDE_CONFIG_DIR/themes" "$MEMPALACE_PALACE_PATH"
        ln -sfn ${../raw/themes/claude-personal.json} "$CLAUDE_CONFIG_DIR/themes/personal.json"
        exec ${pkgs.claude-code}/bin/claude "$@"
      '';
    };

    ".local/bin/codex-personal" = {
      executable = true;
      text = ''
        #!/bin/sh
        ${requireVault "codex-personal"}
        export CODEX_HOME="$HOME/Personal/.codex"
        mkdir -p "$CODEX_HOME"
        # Not exec: the shell has to outlive codex to reset the background, to
        # the terminal's default. Zellij applies both codes to this pane only.
        if [ -t 1 ]; then
          trap 'printf "\033]111\033\\"' EXIT
          trap : INT
          trap 'exit 129' HUP
          trap 'exit 143' TERM
          printf '\033]11;#2a1f33\033\\'
        fi
        ${pkgs.codex}/bin/codex "$@"
      '';
    };

    ".local/bin/ant-personal" = {
      executable = true;
      text = ''
        #!/bin/sh
        ${requireVault "ant-personal"}
        export ANTHROPIC_CONFIG_DIR="$HOME/Personal/.config/anthropic"
        mkdir -p "$ANTHROPIC_CONFIG_DIR"
        exec ${pkgs.callPackage ./pkgs/ant.nix { }}/bin/ant "$@"
      '';
    };

    # Forgejo CLI. Personal-only, so it's plain `fj` with no work counterpart.
    # Its logins (keys.json) live in ~/.local/share/forgejo-cli, a hardcoded
    # path, so this swaps in the vault copy the same way antigravity-personal
    # does (antigravity.nix).
    ".local/bin/fj" = {
      executable = true;
      text = ''
        #!/bin/sh
        ${requireVault "fj"}
        dir="$HOME/Personal/.local/share/forgejo-cli"
        mkdir -p "$dir" "$HOME/.local/share/forgejo-cli"
        exec ${pkgs.bubblewrap}/bin/bwrap \
          --dev-bind / / \
          --bind "$dir" "$HOME/.local/share/forgejo-cli" \
          -- ${pkgs.forgejo-cli}/bin/fj "$@"
      '';
    };
  };
}
