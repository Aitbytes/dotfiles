# Fonts (repris de nixos-hp, allégé).
{ pkgs, ... }:

{
  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      noto-fonts noto-fonts-cjk-sans noto-fonts-color-emoji
      liberation_ttf dejavu_fonts
      font-awesome powerline-fonts powerline-symbols
      ubuntu-sans
      # nixpkgs récent : paquets individuels (l'API `.override { fonts = ...; }` a disparu)
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
    ];
  };
}
