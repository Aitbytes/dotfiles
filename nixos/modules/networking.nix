# NetworkManager (Wi-Fi only on this laptop), Tailscale, SSH (port 69), firewall.
{ ... }:

{
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";   # plus léger ; sinon "wpa_supplicant"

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
