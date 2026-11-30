# System-wide apps. `pi` est construit depuis le flake llm-agents (épinglé),
# exactement comme sur nixos-hp ; `t3` vient de nixpkgs.
{ pkgs, lib, llm-agents, ... }:

let
  src = llm-agents.outPath;
  # Même recette que la config actuelle : callPackage direct de packages/pi.
  pi = pkgs.callPackage "${src}/packages/pi/package.nix" {
    mkUpdater = import "${src}/lib/mk-updater.nix" { inherit (pkgs) lib; };
    versionCheckHomeHook = pkgs.callPackage "${src}/packages/versionCheckHomeHook/package.nix" { };
    formatelf = pkgs.callPackage "${src}/packages/formatelf/package.nix" { };
  };
in
{
  environment.systemPackages = with pkgs; [
    # priorités utilisateur
    brave google-chrome
    alacritty zellij
    pi
    t3code

    # CLI / dev
    ripgrep fd jq yq git gh fzf eza btop lazygit neovim tmux stow
    nodejs_22 bun uv pipx rustup go gcc clang gnumake pkg-config
    python3                    # venv des skills agent-stack
    vault glib                  # skill secrets-management ; gdbus/gdbus call pour scripts KDE
    wget curl rsync rclone unzip file

    # à réactiver au besoin (nécessitent des entrées allowUnfreePredicate) :
    # obsidian beeper
  ];
}
