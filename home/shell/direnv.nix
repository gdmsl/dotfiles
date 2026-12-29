# Loads a directory's .envrc on cd (after `direnv allow`). nix-direnv caches
# `use flake` so the devShell isn't re-evaluated every time.

{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
