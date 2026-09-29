{
  pkgs,
  lib,
  ...
}: {
  imports = [../../system/packages/scripts];
  programs.fish.enable = true;
  users.defaultUserShell = pkgs.fish;

  environment.systemPackages = with pkgs; [
    gcc
    vim
    neovim
    git
    fastfetch
    pipes
    lf
    yazi
    fzf
    ripgrep
    fd
    bat
    eza
    parted
    htop
    hyperfine
    zoxide
    dysk
    nvd
    man-pages
    man-pages-posix
    tmux
    dotter #manage dotfiles
    tree-sitter

    alejandra
    nil # language server, should do something about these
  ];

  nixpkgs.config.allowUnfreePredicate = pkgs:
    builtins.elem (lib.getName pkgs) [
      "minecraft-server"
    ];
}
