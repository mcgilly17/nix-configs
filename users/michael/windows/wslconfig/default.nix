# .wslconfig — WSL2 tuning
# Synced to %USERPROFILE%\.wslconfig (home root).
# Changes take effect after `wsl --shutdown` + restart.
#
# Mirrored networking needs Windows 11 22H2+. To let SSH in to WSL, run once in
# an elevated PowerShell:
#   New-NetFirewallHyperVRule -Name WSL-SSH -DisplayName "WSL SSH" -Direction Inbound -VMCreatorId '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}' -Protocol TCP -LocalPorts 22
{ pkgs, ... }:
let
  wslconfigContent = ''
    [wsl2]
    memory=16GB
    swap=4GB
    networkingMode=mirrored
    nestedVirtualization=true

    [experimental]
    autoMemoryReclaim=gradual
    sparseVhd=true
  '';
in
{
  windows.configFiles.".wslconfig" = pkgs.writeText "wslconfig" wslconfigContent;
}
