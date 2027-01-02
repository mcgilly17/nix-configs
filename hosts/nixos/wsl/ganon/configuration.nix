# Ganon - NixOS WSL host, inside Windows on the gaming PC
# Shares its hostname with Windows and the dual-boot NixOS (../../ganon)
# Primary Windows development machine with GPU
{ ... }:

{
  imports = [
    # Shared WSL configuration
    ../common
  ];

  # Host specification
  hostSpec = {
    hostName = "ganon-wsl"; # flake attr and users/michael/hosts file
    hasGPU = true;
  };

  networking.hostName = "ganon";
}
