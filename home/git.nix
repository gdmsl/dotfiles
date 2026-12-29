{ pkgs, ... }:

let
  ghCredential = "!${pkgs.gh}/bin/gh auth git-credential";
in
{
  programs.git = {
    enable = true;

    signing.format = null; # no commit signing

    lfs.enable = true;

    settings = {
      # ── Identity ────────────────────────────────────────────────────
      user = {
        name = "Guido Masella";
        email = "guido.masella@gmail.com";
      };

      # ── Core settings ───────────────────────────────────────────────
      merge.conflictstyle = "diff3"; # show base version in conflicts
      pull.rebase = true;
      diff.colorMoved = "default";
      init.defaultBranch = "main";
      fetch.prune = true; # drop deleted remote branches

      # ── Aliases ─────────────────────────────────────────────────────
      alias = {
        # git change-commits GIT_AUTHOR_EMAIL <old> <new> [revisions]
        change-commits = ''!f() { VAR=$1; OLD=$2; NEW=$3; shift 3; git filter-branch --env-filter "if [ \"\$$VAR\" = '$OLD' ]; then export $VAR='$NEW'; fi" "$@"; }; f'';
        st = "status -sb";
        co = "checkout";
        c = "commit";
        ci = "commit";
        p = "push";
        l = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --decorate --date=short";
      };

      github.user = "gdmsl";

      # Use gh's login for GitHub over HTTPS. The empty string clears any
      # helper set earlier.
      "credential \"https://github.com\"".helper = [
        ""
        ghCredential
      ];
      "credential \"https://gist.github.com\"".helper = [
        ""
        ghCredential
      ];

      # URL shortcut: `git clone aur:package-name`
      "url \"https://aur.archlinux.org/\"" = {
        insteadOf = "aur:";
      };
    };

    # ── Conditional include ─────────────────────────────────────────
    # Work email. Includes land after [user] in the file, so they win.
    includes = [
      {
        condition = "gitdir:~/Code/";
        contents = {
          user = {
            email = "guido.masella@qperfect.io";
            name = "Guido Masella";
          };
        };
      }
    ];
  };

  # ── Delta (diff pager) ──────────────────────────────────────────────────
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true; # use n/N to jump between diff sections
      light = false;
      side-by-side = false;
      line-numbers = true;
      syntax-theme = "TwoDark";
    };
  };
}
