{
  description = "Mcgilly17 nix configuration WIP - will support MacOS, Linux and WSL";

  inputs = {
    #################### Official Package Sources ####################

    # NixPkgs official github; Following unstable by default
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/release-23.11";

    # Hardware control
    nix-hardware.url = "github:nixos/nixos-hardware";

    # Home manager, for managing user configs etc
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Mac OS management through Darwin
    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Intel Mac stack: nixpkgs unstable (26.11) dropped x86_64-darwin, so
    # Intel machines (glados) pin the 26.05 stable branch, which receives
    # security fixes until the end of 2026. After EOL this stack freezes
    # but keeps building.
    nixpkgs-x86-darwin.url = "github:nixos/nixpkgs/nixpkgs-26.05-darwin";
    darwin-x86 = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-x86-darwin";
    };
    home-manager-x86 = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-x86-darwin";
    };

    #################### Utilities / Extras ####################

    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
      # Follow a root-level brew-src so the flake-update bot keeps the brew
      # binary in lockstep with homebrew-core/cask (else brew drifts behind
      # its taps and formulae use DSL the older brew can't read).
      inputs.brew-src.follows = "brew-src";
    };

    # Secrets management
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # glados swaps this in for `catppuccin` (see its specialArgs). Pinned:
    # later main needs a newer rustc than 26.05 ships (whiskers 2.10.0),
    # and release-26.05 lacks catppuccin.autoEnable. Follows 26.05 because
    # unstable's lib.systems.flakeExposed dropped x86_64-darwin. Delete
    # with glados.
    catppuccin-x86 = {
      url = "github:catppuccin/nix/feac189528d08ca7c46bf1605d84b78ea5fe8263";
      inputs.nixpkgs.follows = "nixpkgs-x86-darwin";
    };

    # Walker v2 launcher
    walker.url = "github:abenz1267/walker";

    _1password-shell-plugins = {
      url = "github:1Password/shell-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative partitioning and formatting
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixOS on Windows Subsystem for Linux
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Remote NixOS installation
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Remote NixOS deployment
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #################### Non Flakes ####################
    brew-src = {
      url = "github:Homebrew/brew";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    # Upstream worktrunk tap - ships prebuilt binaries, unlike the
    # homebrew-core formula which has no x86_64-darwin bottle.
    homebrew-worktrunk = {
      url = "github:max-sixty/homebrew-worktrunk";
      flake = false;
    };
    # Maintained Brooklyn screensaver fork (the original is abandoned).
    homebrew-nozomiishii = {
      url = "github:nozomiishii/homebrew-tap";
      flake = false;
    };

    # Devenv - pinned to fix "Exclusion ranges overlap" bug in 2.0.1
    devenv.url = "github:cachix/devenv/latest";

    #################### Personal Repositories ####################

    # Private secrets repo.
    # Authenticate via https and use shallow clone
    nix-secrets = {
      url = "git+https://github.com/mcgilly17/nix-secrets.git?ref=main&shallow=1";
      inputs = { };
    };
    mosaic = {
      url = "github:mcgilly17/Mosaic";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixvim.inputs.nixpkgs.follows = "nixpkgs";
    };
    # glados swaps this in for `mosaic` (see overlays/default.nix): nixpkgs
    # unstable dropped x86_64-darwin, so its editor stack builds from 26.05.
    # Delete with glados.
    mosaic-x86 = {
      url = "github:mcgilly17/Mosaic";
      inputs.nixpkgs.follows = "nixpkgs-x86-darwin";
      inputs.nixvim.inputs.nixpkgs.follows = "nixpkgs-x86-darwin";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      darwin,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      inherit (self) outputs;

      forAllSystems = lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];

      myVars = import ./resources/vars.nix { inherit inputs lib; };
      myLibs = import ./resources/libs.nix { inherit lib; };

      # Add custom libs, vars, nixpkgs instance, and all the inputs to mySpecialArgs,
      # so they can be used in all downstream modules.
      specialArgs = {
        inherit
          inputs
          outputs
          myVars
          myLibs
          nixpkgs
          ;
      };
    in
    {
      overlays = import ./overlays { inherit inputs outputs; };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);

      darwinConfigurations = {
        # Mac Studio M5 Ultra
        bowser = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          inherit specialArgs;
          modules = [
            ./hosts/bowser
          ];
        };

        # Mac Pro 2019 (Intel) - built from the pinned x86_64-darwin stable
        # stack (see the nixpkgs-x86-darwin input comment)
        glados = inputs.darwin-x86.lib.darwinSystem {
          system = "x86_64-darwin";
          specialArgs = specialArgs // {
            nixpkgs = inputs.nixpkgs-x86-darwin;
            inputs = inputs // {
              catppuccin = inputs.catppuccin-x86;
            };
          };
          modules = [
            ./hosts/glados
          ];
        };

        # MacBook Air (Apple Silicon)
        shodan = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          inherit specialArgs;
          modules = [
            ./hosts/shodan
          ];
        };
      };

      # NixOS system configurations
      nixosConfigurations = {
        ganon = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/ganon
          ];
        };

        # Zenith K3s Cluster - Control plane
        zenith-0 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/rk1/zenith-0
          ];
        };

        # Zenith K3s Cluster - Control plane
        zenith-1 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/rk1/zenith-1
          ];
        };

        # Zenith K3s Cluster - Agent
        zenith-2 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/rk1/zenith-2
          ];
        };

        # Zenith K3s Cluster - Agent
        zenith-3 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/rk1/zenith-3
          ];
        };

        # WSL Hosts
        # Ganon's WSL - same hostname as the dual boot above, so it needs its
        # own attr: rebuild it with .#ganon-wsl
        ganon-wsl = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/wsl/ganon
          ];
        };

        # Mantis - Secondary Windows machine with GPU
        mantis = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          inherit specialArgs;
          modules = [
            ./hosts/nixos/wsl/mantis
          ];
        };
      };

      # Remote deployment via deploy-rs
      deploy.nodes = {
        zenith-1 = {
          hostname = "zenith-1";
          sshUser = "michael";
          remoteBuild = true;
          profiles.system = {
            user = "root";
            path = inputs.deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.zenith-1;
          };
        };

        zenith-2 = {
          hostname = "zenith-2";
          sshUser = "michael";
          remoteBuild = true;
          profiles.system = {
            user = "root";
            path = inputs.deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.zenith-2;
          };
        };

        zenith-3 = {
          hostname = "zenith-3";
          sshUser = "michael";
          remoteBuild = true;
          profiles.system = {
            user = "root";
            path = inputs.deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.zenith-3;
          };
        };

        zenith-0 = {
          hostname = "zenith-0";
          sshUser = "michael";
          remoteBuild = true;
          profiles.system = {
            user = "root";
            path = inputs.deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.zenith-0;
          };
        };
      };

      # deploy-rs checks (zenith nodes are aarch64-linux only)
      checks."aarch64-linux" = inputs.deploy-rs.lib.aarch64-linux.deployChecks self.deploy;
    };
}
