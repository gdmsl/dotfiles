# Aliases shared by fish, bash and zsh: a plain attrset, not a module.
#
#   commands   fish abbreviations (the real command shows before you run it),
#              aliases in bash and zsh
#   listing    aliases everywhere, to keep the eza flags off the command line
#
# unlock-personal / lock-personal are in ../personal-vault.nix, as they differ
# per machine.

{
  commands = {
    # Files & directories
    mv = "mv -iv";
    cp = "cp -riv";
    mkdir = "mkdir -vp";

    # Editor
    vim = "nvim";
    vi = "nvim";
    v = "nvim";
    sv = "sudoedit";
    vudo = "sudoedit";

    # Tmux
    t = "tmux";
    tc = "tmux attach";
    ta = "tmux attach -t";
    tl = "tmux ls";
    ts = "tmux new-session -s";
    tk = "tmux kill-session -t";

    # Git
    gg = "lazygit";
    gs = "git st";
    gb = "git checkout -b";
    gc = "git commit";
    gcp = "git commit -p";
    gpp = "git push";
    gp = "git pull";

    # Modern CLI replacements
    grep = "rg";
    fda = "fd -IH";
    rga = "rg -uu";

    # Hardware info
    inxi = "inxi -Fxxxz"; # -z redacts MACs and IPs
    lshw = "lshw -short"; # sudo for full detail
    lspci = "lspci -tv";
    lsusb = "lsusb -tv";

    # systemctl
    s = "systemctl";
    su = "systemctl --user";
    ss = "systemctl status";
    sl = "systemctl --type service --state running";
    slu = "systemctl --user --type service --state running";
    sf = "systemctl --failed --all";

    # journalctl
    jb = "journalctl -b";
    jf = "journalctl -f";
    jg = "journalctl -b --grep";
    ju = "journalctl --unit";
    jm = "journalctl --user";

    # paru (AUR helper, when in an Arch chroot)
    p = "paru";
    pai = "paru -S";
    par = "paru -R";
    pas = "paru -Ss";
    pal = "paru -Q";
    paf = "paru -Ql";
    pao = "paru -Qo";
  };

  listing = {
    ls = "eza --color=always --icons --group-directories-first";
    la = "eza --color=always --icons --group-directories-first --all";
    ll = "eza --color=always --icons --group-directories-first --all --long";
    tree = "eza --color=always --icons --group-directories-first --tree";
    l = "ll";
  };
}
