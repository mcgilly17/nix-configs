# WSL2 Base Configuration Module
# Configures NixOS for Windows Subsystem for Linux 2
{
  lib,
  inputs,
  ...
}:

{
  imports = [
    inputs.nixos-wsl.nixosModules.default
  ];

  wsl = {
    enable = true;
    defaultUser = "michael";
    # Enable Windows interop (access to Windows executables)
    interop = {
      register = true;
      includePath = true;
    };
    # Mount Windows drives
    wslConf = {
      automount = {
        enabled = true;
        root = "/mnt";
        options = "metadata,umask=22,fmask=11";
      };
      network = {
        generateHosts = true;
        generateResolvConf = true;
      };
    };
  };

  # Disable services incompatible with WSL2
  services.xserver.enable = lib.mkForce false;
  networking.networkmanager.enable = lib.mkForce false;

  # WSL handles networking
  networking.useDHCP = lib.mkDefault false;

  # Tailscale runs on Windows only; mirrored networking shares it with WSL
  # (users/michael/windows/wslconfig). Running it in both breaks WSL's traffic:
  # https://tailscale.com/docs/install/windows/wsl2
  disabledModules = [ ./tailscale.nix ];

  # Optimize boot for WSL (no bootloader needed)
  boot = {
    loader = {
      grub.enable = false;
      systemd-boot.enable = false;
    };
    # WSL-specific kernel modules
    initrd.availableKernelModules = [ ];
    kernelModules = [ ];
  };
}
