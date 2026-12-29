# Bash, the fallback shell.

let
  aliases = import ./_aliases.nix;
in
{
  programs.bash = {
    enable = true;

    historyControl = [
      "ignoreboth"
      "erasedups"
    ]; # ignoreboth: dupes and space-prefixed
    historySize = 50000;
    historyFileSize = 50000;

    shellOptions = [
      "histappend"
      "checkwinsize"
      "globstar" # recursive **
    ];

    initExtra = ''
      # Machine-specific config kept out of Nix
      [ -f "$HOME/.bashrc.local" ] && source "$HOME/.bashrc.local"

      set -o vi

      # Write history after each command so other terminals see it
      PROMPT_COMMAND="history -a; ''${PROMPT_COMMAND:-}"
    '';

    shellAliases = aliases.commands // aliases.listing;
  };
}
