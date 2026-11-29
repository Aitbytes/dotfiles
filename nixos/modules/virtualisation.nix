# Containers / VMs (aligné sur nixos-hp).
{ pkgs, ... }:

{
  virtualisation.containers.enable = true;

  virtualisation.docker = {
    enable = true;
    rootless = { enable = true; setSocketVariable = true; };
  };

  virtualisation.podman = {
    enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
  };
  programs.virt-manager.enable = true;
}
