# Google's agent CLI: `agy` for work, `antigravity-personal` for the personal
# account. Not in common.nix, unlike the other agents: its prebuilt binary needs
# the PCLMUL CPU instruction, which some servers lack, and then the build fails.

{ pkgs, ... }:

let
  requireVault = import ./_require-vault.nix { inherit pkgs; };
in
{
  home.packages = [ pkgs.antigravity-cli ];

  home.file = {
    # antigravity-cli has no variable to move its config directory: it is
    # hardcoded to ~/.gemini. It writes ~/.gemini/config and
    # ~/.gemini/antigravity-cli, inheriting the directory from the gemini-cli it
    # replaced. So this keeps using the same vault directory, and a login made
    # under the old gemini-personal still applies.
    #
    # Overriding $HOME would also hide the git identity and SSH keys from
    # anything it shells out to, so instead bubblewrap swaps just that one
    # directory: --dev-bind passes the filesystem through unchanged, then --bind
    # puts the vault copy over ~/.gemini.
    #
    # That swap only exists inside this process and its children, so a plain
    # `agy` elsewhere still sees the real directory.
    ".local/bin/antigravity-personal" = {
      executable = true;
      text = ''
        #!/bin/sh
        ${requireVault "antigravity-personal"}
        dir="$HOME/Personal/.gemini"
        # bwrap needs both paths to exist before binding one over the other.
        mkdir -p "$dir/antigravity-cli/themes" "$HOME/.gemini"
        ln -sfn ${../raw/themes/antigravity-personal.json} "$dir/antigravity-cli/themes/personal.json"
        exec ${pkgs.bubblewrap}/bin/bwrap \
          --dev-bind / / \
          --bind "$dir" "$HOME/.gemini" \
          -- ${pkgs.antigravity-cli}/bin/agy "$@"
      '';
    };
  };
}
