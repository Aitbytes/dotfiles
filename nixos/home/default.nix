# home-manager entrypoint. Les dotfiles restent la source de vérité via stow.
{ config, pkgs, lib, ... }:

{
  imports = [ ./kde.nix ./shell.nix ./packages.nix ./hyprland-reflexes.nix ./tiling.nix ];

  home.username = "a8taleb";
  home.homeDirectory = "/home/a8taleb";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  # Re-applique les paquets stow utiles sous KDE à chaque activation.
  home.activation.stow = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -d "$HOME/dotfiles" ]; then
      ${pkgs.stow}/bin/stow -d "$HOME/dotfiles" -t "$HOME" \
        alacritty zsh bash vim nvim zellij rclone wal wallust 2>/dev/null || true
    fi
  '';
}
