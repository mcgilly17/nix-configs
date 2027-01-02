# Ganon - Gaming PC Configuration
# x86_64-linux with NVIDIA GPU, dual-boot with Windows
{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    # Hardware & Disk
    # ./hardware-configuration.nix
    inputs.disko.nixosModules.disko
    ./disks.nix

    # NixOS system modules
    ../../../modules/nixos/common.nix
    ../../../modules/nixos/apps/desktop.nix
    ../../../modules/nixos/apps/development
    ../../../modules/nixos/greeters/regreet.nix
    ../../../modules/nixos/sops.nix

    # User configs
    ../../../users/michael
  ];

  # Host specification
  hostSpec = {
    hostName = "ganon";
    isGaming = true;
  };

  # Set hostname
  networking.hostName = "ganon";

  # WSL on this PC has the same hostname, so a rebuild there that picks the
  # config by hostname would land here and install a bootloader into WSL.
  system.preSwitchChecks.notWSL = ''
    if grep -qi microsoft /proc/version; then
      echo "This is the dual-boot config. In WSL, rebuild with --flake .#ganon-wsl" >&2
      exit 1
    fi
  '';

  # Boot configuration
  boot = {
    # GRUB bootloader with EFI for dual-boot with Windows
    loader = {
      grub = {
        enable = true;
        useOSProber = true;
        efiSupport = true;
        device = "nodev";
        # Theme handled by catppuccin module
        gfxmodeEfi = "2560x1440";
        gfxpayloadEfi = "keep"; # Pass GRUB resolution to Linux
      };
      efi.canTouchEfiVariables = true;
    };

    # Plymouth boot splash (pretty LUKS password prompt)
    plymouth = {
      enable = true;
      # Use a nice monospace font for password input
      font = "${pkgs.jetbrains-mono}/share/fonts/truetype/JetBrainsMono-Regular.ttf";
      # Hide the default NixOS logo
      logo = pkgs.runCommand "transparent.png" { } ''
        ${pkgs.imagemagick}/bin/convert -size 1x1 xc:transparent $out
      '';
      # Force DRM renderer for NVIDIA framebuffer
      extraConfig = ''
        DeviceScale=1
      '';
    };

    # Enable systemd in initrd for graphical LUKS password prompt
    initrd.systemd.enable = true;

    # Silent boot (hide text, show plymouth)
    consoleLogLevel = 3;
    initrd.verbose = false;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
      # NVIDIA framebuffer for Plymouth at native resolution
      "nvidia_drm.fbdev=1"
      # Preserve VRAM during suspend (required for sleep/wake)
      "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
    ];

    # Gaming-specific kernel settings
    kernel.sysctl = {
      "vm.max_map_count" = 2147483642; # Helps with gaming performance
    };

    # Required for Sunshine virtual input devices
    kernelModules = [ "uinput" ];
  };

  # NVIDIA drivers (hardware requirement)
  hardware.nvidia = {
    modesetting.enable = true;
    # Enable power management for proper sleep/wake
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    # Try proprietary modules if open has sleep issues (uncomment to switch)
    open = true; # Use open kernel modules (recommended for RTX 30 series+)
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # NVIDIA suspend/resume services (critical for sleep/wake)
  # These save/restore GPU state during sleep
  systemd.services = {
    nvidia-suspend = {
      enable = true;
      wantedBy = [ "suspend.target" ];
    };
    nvidia-resume = {
      enable = true;
      wantedBy = [ "suspend.target" ];
    };
    nvidia-hibernate = {
      enable = true;
      wantedBy = [ "hibernate.target" ];
    };
  };

  # Enable OpenGL (required for NVIDIA)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ nvidia-vaapi-driver ];
  };

  # Gaming performance optimization (system-level)
  programs.gamemode = {
    enable = true;
    enableRenice = true;
    settings = {
      general = {
        softrealtime = "auto";
        renice = 15;
      };
    };
  };

  # Hyprland (Wayland compositor)
  programs.hyprland = {
    enable = true;
    xwayland.enable = true; # For X11 apps (Steam, etc.)
  };

  # XDG Portal (screen sharing, file pickers, etc.)
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # NVIDIA + Wayland environment variables (critical for Hyprland)
  environment.sessionVariables = {
    # Hardware cursors not yet working on NVIDIA
    WLR_NO_HARDWARE_CURSORS = "1";
    # Use NVIDIA GBM backend
    GBM_BACKEND = "nvidia-drm";
    # Use NVIDIA driver for Wayland
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    # Enable Wayland for Electron apps
    NIXOS_OZONE_WL = "1";
    # Qt apps use Wayland
    QT_QPA_PLATFORM = "wayland";
    # Firefox uses Wayland
    MOZ_ENABLE_WAYLAND = "1";
  };

  # Essential packages for Hyprland setup
  environment.systemPackages = with pkgs; [
    kitty # Terminal
    waybar # Status bar
    wofi # App launcher
    mako # Notifications
    grim # Screenshot
    slurp # Screen region select
    wl-clipboard # Clipboard
    swww # Wallpaper
    liquidctl # Water cooling control (farbwerk 360, OCTO)
    openrgb-with-all-plugins # RGB control (motherboard, etc.)
  ];

  # Enable sound (PipeWire)
  security.rtkit.enable = true;

  # udev rules
  services.udev = {
    # Sunshine virtual input (uinput)
    extraRules = ''
      KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", TAG+="uaccess", GROUP="input", MODE="0660"
    '';
    # liquidctl rules for Aquacomputer devices (OCTO, Farbwerk 360)
    packages = [ pkgs.liquidctl ];
  };

  # Services
  services = {
    # NVIDIA driver - xserver.enable required to load drivers even for Wayland
    xserver = {
      enable = true;
      videoDrivers = [ "nvidia" ];
    };

    # Sunshine for remote desktop (Moonlight client)
    sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true; # Required for Wayland capture
      openFirewall = true;
    };

    # OpenRGB for motherboard RGB control
    hardware.openrgb.enable = true;

    # PipeWire audio
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  system.stateVersion = "24.05";
}
