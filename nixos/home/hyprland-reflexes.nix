# KDE Plasma 6 : réflexes Hyprland sur KWin.
#
# KWin sait déjà tout faire. Trois briques :
#   1. kglobalshortcutsrc : remap des raccourcis NATIFS KWin/Plasma/ksmserver.
#      ⚠ Plasma 6 stocke les raccourcis par composant : `[kwin]`, `[plasmashell]`,
#      `[ksmserver]` (et non `[services][xxx][Global Shortcuts]`, ancien format).
#      Format d'une valeur : `actuel,défaut,commentaire` ; plusieurs raccourcis
#      dans un champ = séparés par une TABULATION. On écrit les deux premiers
#      champs identiques pour être robuste à l'ordre.
#   2. Script KWin (API officielle `registerShortcut`) pour les raccourcis qui
#      lancent une commande/D-Bus : Super+Entrée → alacritty, Super+D → KRunner,
#      Super+Shift+E → logout.
#   3. Service user systemd pour lancer alacritty dans la session graphique.
{ lib, pkgs, ... }:

let
  # Actions natives KWin → raccourci voulu (TAB = plusieurs raccourcis).
  kwinKeys = {
    "Switch to Desktop 1"  = "Meta+1";
    "Switch to Desktop 2"  = "Meta+2";
    "Switch to Desktop 3"  = "Meta+3";
    "Switch to Desktop 4"  = "Meta+4";
    "Switch to Desktop 5"  = "Meta+5";
    "Switch to Desktop 6"  = "Meta+6";
    "Switch to Desktop 7"  = "Meta+7";
    "Switch to Desktop 8"  = "Meta+8";
    "Switch to Desktop 9"  = "Meta+9";
    "Switch to Desktop 10" = "Meta+0";
    # Clavier AZERTY : Super+Maj+<chiffre> produit le keysym chiffre.
    # KDE n'a pas de bureaux par écran, mais on déplace la fenêtre active
    # entre les écrans (indices 0-based) — l'équivalent « app par écran ».
    "Window to Screen 0" = "Meta+Shift+1";
    "Window to Screen 1" = "Meta+Shift+2";
    "Window to Screen 2" = "Meta+Shift+3";
    # Focus directionnel façon vim (les noms KWin sont « Switch Window … »).
    "Switch Window Left"  = "Meta+H";
    "Switch Window Down"  = "Meta+J";
    "Switch Window Up"    = "Meta+K";
    "Switch Window Right" = "Meta+L";
    # Fenêtre
    "Window Close"      = "Meta+X	Alt+F4";
    "Window Fullscreen" = "Meta+F";
    "Window Maximize"   = "Meta+Shift+F";
    # Libère Meta+D (au profit de KRunner, via le script KWin)
    "Show Desktop" = "none";
  } // lib.listToAttrs (map (n: {
    # Libère les anciens « Window to Desktop N » (en conflit avec les écrans).
    name = "Window to Desktop ${toString n}";
    value = "none";
  }) (lib.range 1 10));

  # Conflits à libérer : la barre des tâches (plasmashell) prend Meta+1..9.
  plasmaKeys = lib.listToAttrs (map (n: {
    name = "activate task manager entry ${toString n}";
    value = "none";
  }) (lib.range 1 10));

  ksmserverKeys = {
    "Lock Session" = "Meta+Shift+X";
  };

  kwriteconfig6 = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";
  qdbus = "${pkgs.kdePackages.qttools}/bin/qdbus";

  kw = group: key: val:
    let v = if val == null then "none" else val;
    in ''${kwriteconfig6} --file "$CFG" --group "${group}" --key "${key}" "${v},${v},${key}"'';

  # kwinrc : comportement KWin + plugins (≠ kglobalshortcutsrc).
  kwk = group: key: val:
    ''${kwriteconfig6} --file "$KWINRC" --group "${group}" --key "${key}" "${val}"'';

  shortcutLines = group: attrs:
    lib.mapAttrsToList (k: v: kw group k v) attrs;

  applyShortcuts = pkgs.writeShellScript "kde-hyprland-shortcuts.sh" ''
    set -u
    CFG="''${XDG_CONFIG_HOME:-$HOME/.config}/kglobalshortcutsrc"
    KWINRC="''${XDG_CONFIG_HOME:-$HOME/.config}/kwinrc"
    export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    export DBUS_SESSION_BUS_ADDRESS="unix:path://$XDG_RUNTIME_DIR/bus"

    # IMPORTANT : kglobalaccel réécrit le fichier avec ses valeurs en mémoire
    # quand il s'arrête/redémarre. On l'arrête D'ABORD, puis on écrit, puis on
    # relance — sinon nos modifications sont écrasées.
    systemctl --user stop plasma-kglobalaccel.service 2>/dev/null || true
    pkill -x kglobalaccel 2>/dev/null || true
    sleep 1

    touch "$CFG"
    # Nettoie les anciennes sections échappées écrites par erreur
    # ([services\x5d\x5bkwin\x5d\x5bGlobal Shortcuts]).
    sed -i '/^\[services/,/^$/d' "$CFG" 2>/dev/null || true

    ${lib.concatStringsSep "\n" (shortcutLines "kwin" kwinKeys)}
    ${lib.concatStringsSep "\n" (shortcutLines "plasmashell" plasmaKeys)}
    ${lib.concatStringsSep "\n" (shortcutLines "ksmserver" ksmserverKeys)}

    # Comportement KWin (merge) — dans kwinrc
    ${kwk "Windows" "FocusPolicy" "FocusFollowsMouse"}
    ${kwk "Windows" "AutoRaise" "false"}
    ${kwk "Windows" "BorderActiveSize" "2"}
    ${kwk "Windows" "BorderInactiveSize" "1"}
    ${kwk "Desktops" "Number" "10"}
    ${kwk "Desktops" "Names" "1,2,3,4,5,6,7,8,9,10"}
    ${kwk "Plugins" "hypr-keysEnabled" "true"}
    ${kwk "Plugins" "poloniumEnabled" "true"}

    # relance kglobalaccel (il lit la config corrigée)
    systemctl --user start plasma-kglobalaccel.service 2>/dev/null \
      || { setsid kglobalaccel >/dev/null 2>&1 & }
    sleep 1

    # charge le script KWin à chaud (0 = déjà chargé, sinon id)
    ${qdbus} org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript \
      "$HOME/.local/share/kwin/scripts/hypr-keys/contents/code/main.js" hypr-keys >/dev/null 2>&1 || true
    ${qdbus} org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null 2>&1 || true
    ${qdbus} org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
  '';

  kwinScript = pkgs.stdenvNoCC.mkDerivation {
    pname = "kwin-script-hypr-keys";
    version = "1.0";
    src = ./.;
    dontBuild = true;
    dontUnpack = true;
    installPhase = ''
      mkdir -p $out/contents/code
      cat > $out/contents/code/main.js <<'JS'
      // Raccourcis façon Hyprland qui lancent une commande / un appel D-Bus.
      registerShortcut("HyprAlacritty", "Alacritty (Super+Entrée)", "Meta+Return", function() {
          callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
                   "org.freedesktop.systemd1.Manager", "StartUnit",
                   "plasma-alacritty-hypr.service", "replace");
      });
      registerShortcut("HyprKRunner", "KRunner (Super+D)", "Meta+D", function() {
          callDBus("org.kde.krunner", "/App", "org.kde.krunner.App", "display");
      });
      registerShortcut("HyprLogout", "Fermer la session (Super+Shift+E)", "Meta+Shift+E", function() {
          callDBus("org.kde.ksmserver", "/KSMServer", "org.kde.KSMServerInterface", "logout", 0, 0, 0);
      });
      JS
      cat > $out/metadata.json <<'META'
      {
        "KPlugin": { "Id": "hypr-keys", "Name": "Hyprland keys", "Version": "1.0", "License": "MIT" },
        "X-Plasma-API": "javascript", "X-Plasma-MainScript": "code/main.js"
      }
      META
    '';
  };
in
{
  # Script KWin persistant (~/.local/share/kwin/scripts/hypr-keys)
  home.file.".local/share/kwin/scripts/hypr-keys/metadata.json".source = "${kwinScript}/metadata.json";
  home.file.".local/share/kwin/scripts/hypr-keys/contents/code/main.js".source = "${kwinScript}/contents/code/main.js";

  # Service user : lance alacritty dans la session (nouveau terminal à chaque appui).
  systemd.user.services.plasma-alacritty-hypr = {
    Unit.Description = "Alacritty (raccourci Super+Entrée)";
    Service = {
      Type = "oneshot";
      # Le shell rend la main immédiatement ; KillMode=none empêche systemd de
      # tuer le terminal quand l'unité oneshot se termine.
      KillMode = "none";
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.alacritty}/bin/alacritty >/dev/null 2>&1 &'";
    };
  };

  home.activation.kdeHyprland = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if pgrep -x plasmashell >/dev/null 2>&1 || [ -S "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus" ]; then
      ${applyShortcuts} || true
    fi
  '';
}
