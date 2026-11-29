# Paquets utilisateur (profil home-manager).
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    nodejs_22 bun uv pipx rustup
    ripgrep fd jq yq fzf eza btop lazygit
  ];
}
