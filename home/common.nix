# What the desktop (default.nix) and headless (tty.nix) profiles share. The
# headless one runs on machines without a display, so nothing graphical goes
# in here.

{ pkgs, lib, ... }:

{
  imports = [
    ./shell/fish.nix # primary shell
    ./shell/bash.nix # fallback
    ./shell/zsh.nix # fallback
    ./shell/starship.nix # prompt
    ./shell/atuin.nix # synced shell history
    ./shell/direnv.nix # direnv + nix-direnv
    ./shell/navi.nix # navi cheatsheets (raw/cheats)
    ./git.nix
    ./terminal/tmux.nix
    ./terminal/zellij.nix
    ./editor/neovim.nix
    ./ai.nix # coding agents
    ./personal-vault.nix # unlock-personal / lock-personal
    ./rbw.nix # Vaultwarden CLI: rbw (work), rbwp (personal)
    ./personal-wrappers.nix # claude-personal, codex-personal, fj, …
  ];

  # ── Identity ────────────────────────────────────────────────────────────
  home.username = "gdmsl";
  # mkDefault: gdmsl-cluster in flake.nix has another path.
  home.homeDirectory = lib.mkDefault "/home/gdmsl";

  # The release this config started on, not the current one. Don't bump it.
  home.stateVersion = "24.11";

  programs.home-manager.enable = true;

  # ── Session variables ───────────────────────────────────────────────────
  # Read by login shells, and by graphical apps through the login shell that
  # starts the compositor. Changes need a re-login.
  #
  # SSH_AUTH_SOCK is deliberately absent: gnome-keyring or agent forwarding
  # sets it at runtime, and hardcoding it breaks forwarding over SSH.
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    SUDO_EDITOR = "nvim";
    LESS = "-rF"; # -r = raw control chars, -F = quit if one screen
    MANPAGER = "nvim +Man!";
    MANROFFOPT = "-c";
    GOPATH = "$HOME/Variable/go";
    FZF_DEFAULT_COMMAND = "rg --files --no-ignore-vcs --hidden";
    VCPKG_ROOT = "$HOME/.local/share/vcpkg";
    JULIA_SSH_NO_VERIFY_HOSTS = "git.unistra.fr";
    # Pkg clones with the git CLI, which uses the ssh agent and ~/.ssh/config;
    # its built-in libssh2 often can't talk to a forwarded agent.
    JULIA_PKG_USE_CLI_GIT = "true";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.luarocks/bin"
    "$HOME/.cargo/bin"
    "$HOME/.npm-packages/bin"
    "$HOME/Variable/go/bin"
  ];

  # ── Packages ────────────────────────────────────────────────────────────
  # delta, git-lfs and direnv come from their modules.
  home.packages = with pkgs; [
    # ── Modern CLI replacements ───────────────────────────────────────────
    eza # ls
    fd # find
    ripgrep # grep
    bat # cat
    lazygit
    fzf # fuzzy finder
    zoxide # cd that learns your most-used directories
    procs # ps
    dust # du
    duf # df
    ncdu # interactive disk usage
    grc # colorizer for command output
    hyperfine # command benchmarks
    tokei # lines of code by language
    yazi # file manager
    bottom # system monitor (command: btm)
    jq
    xan # CSV/TSV toolkit (try: xan view)
    tidy-viewer # CSV/TSV pretty printer
    tabiew # CSV/TSV viewer with SQL queries (command: tw)
    glow # markdown pager and browser
    mdcat # inline markdown (images via the kitty protocol)
    unzip
    wget
    curl

    # ── Hardware / system info ────────────────────────────────────────────
    inxi # full report (try: inxi -Fxxxz)
    hwinfo # verbose hardware probe
    dmidecode # BIOS/SMBIOS: RAM slots, firmware, board
    cpufetch
    fastfetch

    # ── Secrets ───────────────────────────────────────────────────────────
    # Setup: `gpg --full-generate-key`, then `pass init <key-id>`.
    gnupg
    pass

    # ── Languages & toolchains ────────────────────────────────────────────
    (import ./pkgs/julia-wrapped.nix { inherit pkgs; })
    lua
    rustup # provides rustc and cargo
    (import ./pkgs/python-wrapped.nix { inherit pkgs; })
    uv
    gcc
    cmake
    ninja
    gnumake

    # ── Dev tools ─────────────────────────────────────────────────────────
    gh
    glab
    jira-cli-go # command: jira
    acli # Atlassian CLI
    kubectl
    opentofu # command: tofu
    (import ./pkgs/mempalace.nix { inherit pkgs lib; })
    podman-compose # needs podman on the host
  ];

  home.file = {
    ".local/bin/git-mkversion" = {
      executable = true;
      source = ../raw/scripts/git-mkversion.sh;
    };
    ".dircolors".source = ../raw/dircolors;
    ".julia/config/startup.jl".source = ../raw/julia/startup.jl;
    ".julia/config/startup_ijulia.jl".source = ../raw/julia/startup_ijulia.jl;
  };
}
