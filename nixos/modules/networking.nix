# NetworkManager (Wi-Fi only on this laptop), Tailscale, SSH (port 69), firewall.
{ pkgs, ... }:

{
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";   # plus léger ; sinon "wpa_supplicant"

  # iwlwifi (Intel) : le power-save provoque des pics de latence (jusqu'à 1,5 s).
  # Option déclarative NM (persistante, s'applique à chaque connexion).
  networking.networkmanager.wifi.powersave = false;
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
