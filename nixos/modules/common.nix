# Portable core: locale, Nix settings, GC, nix-ld, users, base services.
{ config, lib, pkgs, ... }:

{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "a8taleb" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 15d";
  };

  time.timeZone = "Europe/Paris";
  # Enables uinput (ydotool, automatisation clavier/souris).
  hardware.uinput.enable = true;
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };
  console = { font = "Lat2-Terminus16"; useXkbConfig = true; };
  services.xserver.xkb = { layout = "fr"; variant = ""; options = "eurosign:e,caps:escape"; };

  users.mutableUsers = false;
  users.users.a8taleb = {
    isNormalUser = true;
    home = "/home/a8taleb";
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "docker" "lpadmin" ];
    # Hash repris de nixos-hp (a8taleb). À remplacer via `mkpasswd -m sha-512` si besoin.
    hashedPassword = "$6$XxbusaBLiiM0sd30$qrYc9EJfv7UFTL83SQu6Y3cjLKUD47dlKZd/E6IF4wd8Wu4y.TuVUldczfyeKNJ1Lqz4qEAY2tZjvUm6UdUC1/";
  };

  # Let prebuilt (non-Nix) binaries run: pi (bun), t3, Electron apps, etc.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc openssl zlib glib gtk3 gtk4 bzip2 libglvnd mesa libxkbcommon
    nspr nss cups libcap dbus expat libdrm libelf
    SDL2 libusb1 dbus-glib ffmpeg
    libxcb libx11 libxcomposite libxdamage libxext libxfixes libxrandr
  ];

  # electron d'une version jugée « insecure » est tiré par t3code-desktop
  nixpkgs.config.permittedInsecurePackages = [ "electron-40.10.5" ];

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "google-chrome" "obsidian" "beeper" "cursor" "terraform" "packer"
      "vault" "platforms" "minecraft-launcher" "burpsuite"
    ];

  programs.dconf.enable = true;
  services.gvfs.enable = true;
  services.gnome.gnome-keyring.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # --- Station d'agents : jamais de mise en veille ---
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowSuspendThenHibernate = false;
    AllowHybridSleep = false;
  };
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };
}
