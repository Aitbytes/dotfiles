# KDE Plasma 6 : réflexes Hyprland sur KWin.
#
# KWin sait déjà tout faire. Trois briques :
#   1. kglobalshortcutsrc : remap des raccourcis KWin/KRunner/ksmserver
#      (kwriteconfig6 → merge, pas d'écrasement), 10 bureaux, focus suit la souris.
#   2. Script KWin (API officielle `registerShortcut`) pour les raccourcis qui
#      lancent une commande : Super+Entrée → alacritty, Super+Shift+E → logout.
#      Livré dans ~/.local/share/kwin/scripts (persistant, chargé au boot via
#      kwinrc [Plugins]) ; `loadScript` à l'activation pour prise en compte à chaud.
#   3. Service user systemd pour lancer alacritty dans la session graphique.
{ lib, pkgs, ... }:

let
  kwinKeys = {
    "Switch to Desktop 1"  = "Meta+1";  "Window to Desktop 1"  = "Meta+Shift+1";
    "Switch to Desktop 2"  = "Meta+2";  "Window to Desktop 2"  = "Meta+Shift+2";
    "Switch to Desktop 3"  = "Meta+3";  "Window to Desktop 3"  = "Meta+Shift+3";
    "Switch to Desktop 4"  = "Meta+4";  "Window to Desktop 4"  = "Meta+Shift+4";
    "Switch to Desktop 5"  = "Meta+5";  "Window to Desktop 5"  = "Meta+Shift+5";
    "Switch to Desktop 6"  = "Meta+6";  "Window to Desktop 6"  = "Meta+Shift+6";
    "Switch to Desktop 7"  = "Meta+7";  "Window to Desktop 7"  = "Meta+Shift+7";
    "Switch to Desktop 8"  = "Meta+8";  "Window to Desktop 8"  = "Meta+Shift+8";
    "Switch to Desktop 9"  = "Meta+9";  "Window to Desktop 9"  = "Meta+Shift+9";
    "Switch to Desktop 10" = "Meta+0";  "Window to Desktop 10" = "Meta+Shift+0";
    "Switch One Desktop to the Left"  = "Meta+Left";
    "Switch One Desktop to the Right" = "Meta+Right";
    "Window Focus Left"  = "Meta+H";
    "Window Focus Up"    = "Meta+K";
    "Window Focus Down"  = "Meta+J";
    "Window Focus Right" = "Meta+L";
    "Window Close"      = "Meta+X";
    "Window Fullscreen" = "Meta+F";
    "Window Float"      = "Meta+Shift+Space";
    "Window Maximize"   = "Meta+Shift+F";
    "Show Desktop"      = "none";
  };
  otherKeys = {
    "services][plasmashell][Global Shortcuts" = { "activate_application_launcher" = "Meta"; };
    "services][krunner][Global Shortcuts"      = { "run_command" = "Meta+D"; };
    "services][ksmserver][Global Shortcuts"    = { "Lock Session" = "Meta+Shift+X"; };
  };

  kw = group: key: val: ''kwriteconfig6 --file "$CFG" --group "${group}" --key "${key}" "${val}"'';

  applyShortcuts = pkgs.writeShellScript "kde-hyprland-shortcuts.sh" ''
    set -u
    CFG="''${XDG_CONFIG_HOME:-$HOME/.config}/kglobalshortcutsrc"
    touch "$CFG"
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v:
      kw "services][kwin][Global Shortcuts" k "${v}\t${k}\t${k}") kwinKeys)}
    ${lib.concatStringsSep "\n" (lib.concatLists (lib.mapAttrsToList (sec: attrs:
      lib.mapAttrsToList (k: v: kw sec k "${v}\t${k}\t${k}") attrs) otherKeys))}

    # Comportement KWin (merge)
    ${kw "Windows" "FocusPolicy" "FocusFollowsMouse"}
    ${kw "Windows" "AutoRaise" "false"}
    ${kw "Windows" "BorderActiveSize" "2"}
    ${kw "Windows" "BorderInactiveSize" "1"}
    ${kw "Desktops" "Number" "10"}
    ${kw "Desktops" "Names" "1,2,3,4,5,6,7,8,9,10"}
    ${kw "Plugins" "hypr-keysEnabled" "true"}

    export DBUS_SESSION_BUS_ADDRESS="unix:path://''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus"
    # kglobalaccel relit sa config au redémarrage
    systemctl --user restart plasma-kglobalaccel.service 2>/dev/null \
      || { pkill -x kglobalaccel; sleep 1; setsid kglobalaccel >/dev/null 2>&1 & }
    # charge le script KWin à chaud (0 = déjà chargé, sinon id)
    qdbus org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript \
      "$HOME/.local/share/kwin/scripts/hypr-keys/contents/code/main.js" hypr-keys >/dev/null 2>&1 || true
    qdbus org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null 2>&1 || true
    qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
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
      // Raccourcis façon Hyprland qui lancent une commande.
      registerShortcut("HyprAlacritty", "Alacritty (Super+Entrée)", "Meta+Return", function() {
          callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
                   "org.freedesktop.systemd1.Manager", "StartUnit",
                   "plasma-alacritty-hypr.service", "replace");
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

  # Service user : lance alacritty dans la session
  systemd.user.services.plasma-alacritty-hypr = {
    Unit.Description = "Alacritty (raccourci Super+Entrée)";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.alacritty}/bin/alacritty";
    };
  };

  home.activation.kdeHyprland = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if pgrep -x plasmashell >/dev/null 2>&1 || [ -S "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus" ]; then
      ${applyShortcuts} || true
    fi
  '';
}
