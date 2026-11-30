# Hyprland — session Wayland alternative à KDE (coexistence via SDDM).
# Utilise la config migrée (~/dotfiles/hypr → ~/.config/hypr via stow).
{ pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Agent polkit (invites d'authentification dans Hyprland).
  security.polkit.enable = true;

  # Portail Wayland pour le partage d'écran.
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];

  # Outils référencés par la config Hyprland migrée.
  environment.systemPackages = with pkgs; [
    hyprpaper        # fond d'écran (exec-once)
    waybar           # barre (exec-once)
    wofi             # lanceur ($menu)
    hyprshot         # captures (SUPER+Print)
    hyprlock         # verrouillage (SUPER+SHIFT+X)
    hyprpolkitagent  # authentification polkit
    playerctl        # touches média
    brightnessctl    # luminosité
    grim slurp wl-clipboard  # deps de hyprshot
  ];
}
