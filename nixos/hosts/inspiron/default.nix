# Host glue for the Dell Inspiron 5491 2n1.
{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/desktop-kde.nix
    ../../modules/desktop-hyprland.nix
    ../../modules/networking.nix
    ../../modules/virtualisation.nix
    ../../modules/fonts.nix
    ../../modules/packages.nix
  ];

  networking.hostName = "inspiron";
  system.stateVersion = "26.05";   # version de l'install — ne plus changer ensuite

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.loader.grub.enable = false;
}
