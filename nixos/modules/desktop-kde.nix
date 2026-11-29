# KDE Plasma 6 (Wayland) + audio + bluetooth + printing + portals.
{ pkgs, ... }:

{
  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "plasma";
  services.desktopManager.plasma6.enable = true;
  programs.kdeconnect.enable = true;

  # Audio
  security.rtkit.enable = true;                 # manquait sur nixos-hp
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa = { enable = true; support32Bit = true; };
    pulse.enable = true;
  };

  # Bluetooth
  hardware.bluetooth = { enable = true; powerOnBoot = true; };
  services.blueman.enable = true;

  # Input / printing / portals
  services.libinput.enable = true;
  services.printing.enable = true;
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
  };

  environment.systemPackages = with pkgs; [
    kdePackages.dolphin kdePackages.kate kdePackages.konsole
    kdePackages.gwenview kdePackages.okular kdePackages.ark
    kdePackages.kcalc kdePackages.spectacle kdePackages.kio-extras
    kdePackages.breeze kdePackages.qtwayland
  ];
}
