# Fish, the primary shell. Environment variables and PATH come from
# home/common.nix.

{ pkgs, ... }:

let
  aliases = import ./_aliases.nix;
in
{
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      # Without this, `nix-shell` drops you into bash.
      ${pkgs.any-nix-shell}/bin/any-nix-shell fish --info-right | source

      # Cursor shape per vi mode
      set -gx fish_vi_force_cursor 1
      set -gx fish_cursor_default block
      set -gx fish_cursor_insert line blink
      set -gx fish_cursor_visual block
      set -gx fish_cursor_replace_one underscore

      # -h anywhere expands to help highlighted by bat
      abbr -a --position anywhere --set-cursor -- -h "-h 2>&1 | bat --plain --language=help"

      # npm man pages. Set here rather than in home.sessionVariables because
      # the existing path has to come from running `manpath`.
      set -x MANPATH "$HOME/.npm-packages/share/man" (manpath)
    '';

    shellAbbrs = aliases.commands // {
      tad = "tmux attach -d -t";
      ncdu = "ncdu --color dark";
      df = "grc df -h";
      gl = "git l";
      gm = "git branch -l main | rg main > /dev/null 2>&1 && git checkout main || git checkout master";
    };

    shellAliases = aliases.listing // {
      bt = "coredumpctl -1 gdb -A '-ex \"bt\" -q -batch' 2>/dev/null | awk '/Program terminated with signal/,0' | bat -l cpp --no-pager --style plain";
    };

    functions = {
      # g* worktree helpers keep worktrees in ~/projects/git-worktrees/<repo>/
      gw = {
        description = "Create or switch to a git worktree";
        body = ''
          set -l branch $argv[1]
          if test -z "$branch"
              echo "Usage: gw <branch>"
              return 1
          end

          set -l main_wt (git worktree list --porcelain | string replace -rf '^worktree ' "")[1]
          test -n "$main_wt"; or return
          set -l wt_path "$HOME/projects/git-worktrees/"(path basename $main_wt)"/$branch"
          if test -d "$wt_path"
              cd "$wt_path"
          else
              git worktree add "$wt_path" -b "$branch" 2>/dev/null
              or git worktree add "$wt_path" "$branch"
              and cd "$wt_path"
          end
        '';
      };

      gpr = {
        description = "Checkout a GitHub PR into a git worktree";
        body = ''
          set -l pr $argv[1]
          if test -z "$pr"
              echo "Usage: gpr <pr-number>"
              return 1
          end

          set -l main_wt (git worktree list --porcelain | string replace -rf '^worktree ' "")[1]
          test -n "$main_wt"; or return
          set -l wt_path "$HOME/projects/git-worktrees/"(path basename $main_wt)"/pr-$pr"

          if test -d "$wt_path"
              cd "$wt_path"
          else
              set -l branch (gh pr view $pr --json headRefName -q '.headRefName')
              or return
              git fetch origin "pull/$pr/head:$branch" 2>/dev/null
              git worktree add "$wt_path" "$branch"
              and cd "$wt_path"
          end
        '';
      };

      gwl = {
        description = "Fuzzy-pick a git worktree";
        body = ''
          set -l wt (git worktree list --porcelain | string replace -rf '^worktree ' "" | fzf --height=40% --reverse)
          if test -n "$wt"
              cd "$wt"
          end
        '';
      };

      gwr = {
        description = "Remove a git worktree";
        body = ''
          set -l wt_path (git rev-parse --show-toplevel)
          or return
          if test -n "$argv[1]"
              set wt_path $argv[1]
              # relative paths must survive the cd below
              test -e $wt_path; and set wt_path (path resolve $wt_path)
          end

          # git cannot remove the worktree you are standing in
          set -l main_wt (git worktree list --porcelain | string replace -rf '^worktree ' "")[1]
          test -n "$main_wt"; or return
          cd "$main_wt"
          git worktree remove "$wt_path"
        '';
      };

      gwm = {
        description = "Toggle between main and latest git worktree";
        body = ''
          set -l worktrees (git worktree list --porcelain | string replace -rf '^worktree ' "")
          set -l main_wt $worktrees[1]
          set -l current (pwd)

          if test "$current" = "$main_wt"
              set -l latest $worktrees[-1]
              if test "$latest" != "$main_wt"
                  cd "$latest"
              else
                  echo "No other worktrees"
              end
          else
              cd "$main_wt"
          end
        '';
      };

      # Run a uv subcommand against a project, with Julia-style named envs:
      #   uvp @global add ipython   → like `]add` in `julia --project=@global`
      #   uvp @global run ipython   → like `julia --project=@global`
      #   uvp .       run python    → like `julia --project=.`
      # A named env is a bare uv project in ~/.local/share/pyenvs/<name>,
      # created on first use, so it has its own pyproject.toml and uv.lock.
      uvp = {
        description = "Run uv against a project or a named @env";
        body = ''
          if test (count $argv) -lt 2
              echo "Usage: uvp <path|@name> <uv subcommand> [args...]"
              return 1
          end

          set -l p $argv[1]
          if string match -q '@*' -- $p
              set p ~/.local/share/pyenvs/(string sub -s 2 -- $p)
              test -d $p; or uv init --bare -q $p
          end
          uv $argv[2] --project $p $argv[3..]
        '';
      };

      dev = {
        description = "Focus dev workspace, spawn terminal if empty";
        body = ''
          niri msg action focus-workspace "dev" 2>/dev/null
          if not niri msg --json workspaces 2>/dev/null | jq -e 'any(.[]; .name == "dev" and .active_window_id != null)' >/dev/null
              niri msg action spawn -- kitty
          end
        '';
      };
    };

    plugins = [
      {
        name = "done"; # notify when a long command finishes
        src = pkgs.fishPlugins.done.src;
      }
      {
        name = "autopair";
        src = pkgs.fishPlugins.autopair.src;
      }
      {
        name = "sponge"; # drop failed commands from history
        src = pkgs.fishPlugins.sponge.src;
      }
    ];
  };
}
