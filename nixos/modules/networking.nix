# NetworkManager (Wi-Fi only on this laptop), Tailscale, SSH (port 69), firewall.
{ pkgs, ... }:

{
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";   # plus léger ; sinon "wpa_supplicant"

  # iwlwifi (Intel) : le power-save provoque des pics de latence (jusqu'à 1,5 s).
  # Le backend iwd ignore wifi.powersave ; on force via un dispatcher NM
  # (déclenché à chaque connexion, indépendant du backend).
  networking.networkmanager.wifi.powersave = false;
  networking.networkmanager.dispatcherScripts = [
    {
      type = "basic";
      source = pkgs.writeText "wifi-powersave-off" ''
        if [ "$2" != "up" ]; then exit 0; fi
        if [ -n "$DEVICE_IFACE" ] && ${pkgs.iw}/bin/iw dev "$DEVICE_IFACE" info >/dev/null 2>&1; then
          ${pkgs.iw}/bin/iw dev "$DEVICE_IFACE" set power_save off
        fi
      '';
    }
  ];
  environment.systemPackages = [ pkgs.iw ];

  services.openssh = {
    enable = true;
    ports = [ 69 ];
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      X11Forwarding = false;
    };
  };

  services.tailscale.enable = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 69 ];
    checkReversePath = "loose";
    trustedInterfaces = [ "tailscale0" ];
  };
}
