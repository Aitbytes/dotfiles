# NetworkManager (Wi-Fi only on this laptop), Tailscale, SSH (port 69), firewall.
{ pkgs, ... }:

{
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";   # plus léger ; sinon "wpa_supplicant"

  # iwlwifi (Intel) : le power-save provoque des pics de latence (jusqu'à 1,5 s).
  # Désactivé à chaque fois que l'interface apparaît.
  systemd.services.wifi-powersave-off = {
    description = "Désactive le power-save Wi-Fi (latence iwlwifi)";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      for i in $(seq 1 30); do
        if ${pkgs.iw}/bin/iw dev 2>/dev/null | grep -q '^phy'; then
          for dev in $(${pkgs.iw}/bin/iw dev 2>/dev/null | awk '/Interface/{print $2}'); do
            ${pkgs.iw}/bin/iw dev "$dev" set power_save off || true
          done
          exit 0
        fi
        sleep 1
      done
    '';
  };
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
