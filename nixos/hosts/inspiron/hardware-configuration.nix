# Dell Inspiron 5491 2n1 — i7-10510U / UHD 620 / KIOXIA 256GB NVMe.
# Remplace 9c2105cf-28aa-43ca-a7c5-548296188f21 / E1ED-A702 par les valeurs de `blkid` après partitionnement.
# (Ou laisse `nixos-generate-config` le générer puis fusionne les lignes "hardware" ci-dessous.)
{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ "i915" ];      # KMS précoce = pas de flicker au boot KDE
  boot.kernelModules = [ "kvm-intel" ];

  # --- btrfs en clair (pas de LUKS) ---
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/9c2105cf-28aa-43ca-a7c5-548296188f21";
    fsType = "btrfs";
    options = [ "subvol=@" "compress=zstd:3" "noatime" "ssd" "space_cache=v2" "discard=async" ];
  };
  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/9c2105cf-28aa-43ca-a7c5-548296188f21";
    fsType = "btrfs";
    options = [ "subvol=@home" "compress=zstd:3" "noatime" "ssd" "discard=async" ];
  };
  fileSystems."/nix" = {
    device = "/dev/disk/by-uuid/9c2105cf-28aa-43ca-a7c5-548296188f21";
    fsType = "btrfs";
    options = [ "subvol=@nix" "compress=zstd:3" "noatime" "ssd" "discard=async" ];
    neededForBoot = true;
  };
  fileSystems."/.snapshots" = {
    device = "/dev/disk/by-uuid/9c2105cf-28aa-43ca-a7c5-548296188f21";
    fsType = "btrfs";
    options = [ "subvol=@snapshots" "noatime" "ssd" ];
  };
  fileSystems."/var/log" = {
    device = "/dev/disk/by-uuid/9c2105cf-28aa-43ca-a7c5-548296188f21";
    fsType = "btrfs";
    options = [ "subvol=@log" "compress=zstd:3" "noatime" "ssd" ];
  };
  fileSystems."/var/lib" = {
    device = "/dev/disk/by-uuid/9c2105cf-28aa-43ca-a7c5-548296188f21";
    fsType = "btrfs";
    options = [ "subvol=@varlib" "compress=zstd:3" "noatime" "ssd" ];
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/E1ED-A702";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  swapDevices = [ ];
  zramSwap = { enable = true; memoryPercent = 50; algorithm = "zstd"; };

  # --- hardware ---
  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;   # iwlwifi, btintel, i915 GuC/HuC
  hardware.firmware = [ pkgs.sof-firmware ];       # Realtek ALC3204 via SOF — OBLIGATOIRE (sinon pas de son)
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver pkgs.intel-vaapi-driver ];
  };

  # --- power / thermal / updates ---
  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.fwupd.enable = true;

  # Comet Lake s2idle instable sur ce Dell -> deep sleep
  boot.kernelParams = [ "mem_sleep_default=deep" ];
  boot.supportedFilesystems = [ "btrfs" ];

  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
