# KWin auto-tiling : Polonium (équivalent d'un TWM sous Plasma 6).
#
# Polonium est un script KWin (API « declarativescript ») qui tiling
# automatiquement les fenêtres — le plus proche de Hyprland sous KDE.
# Non packagé pour Plasma 6 dans nixpkgs : on installe le .kwinscript publié.
{ pkgs, ... }:

let
  polonium = pkgs.stdenvNoCC.mkDerivation {
    pname = "kwin-script-polonium";
    version = "1.2.2";
    src = pkgs.fetchurl {
      url = "https://github.com/zeroxoneafour/polonium/releases/download/v1.2.2/polonium.kwinscript";
      hash = "sha256-JgmueoXZC9FhRN0f7226tE1fSMJRadomTBWAnndj1/c=";
    };
    nativeBuildInputs = [ pkgs.unzip ];
    dontUnpack = true;
    installPhase = ''
      mkdir -p pkg $out/share/kwin/scripts/polonium
      unzip -q "$src" -d pkg
      cp -r pkg/pkg/. $out/share/kwin/scripts/polonium/
    '';
  };
in
{
  home.file.".local/share/kwin/scripts/polonium".source =
    "${polonium}/share/kwin/scripts/polonium";
}
