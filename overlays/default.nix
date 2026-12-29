#
# This file defines overlays/custom modifications to upstream packages
#
{ inputs, ... }:
{
  # This one brings our custom packages from the 'pkgs' directory
  additions = final: _prev: {
    # Can't get the below to work...will just go with the package route
    # mosaic = inputs.mosaic.overlays.default;
    mosaic =
      let
        inherit (final.stdenv.hostPlatform) system;
        mosaicInput = if system == "x86_64-darwin" then inputs.mosaic-x86 else inputs.mosaic;
      in
      mosaicInput.packages.${system}.default;

  };

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications = final: _prev: {
    # Pin devenv to flake input to avoid nixpkgs lagging behind fixes
    # See: https://github.com/cachix/devenv/issues/2552
    # The devenv flake doesn't build for x86_64-darwin, so Intel Macs
    # (glados) fall back to nixpkgs' devenv.
    inherit (inputs.devenv.packages.${final.stdenv.hostPlatform.system} or _prev) devenv;

    # Eternal Terminal from the 26.05 input on every host. ET carries a
    # wire-protocol version in its ConnectRequest, so the client and etserver
    # must match: unstable ships 7.0.0 but dropped x86_64-darwin, and glados
    # can only reach 6.2.11 - so every host uses 6.2.11. No-op on glados,
    # which already builds from this input.
    inherit (inputs.nixpkgs-x86-darwin.legacyPackages.${final.stdenv.hostPlatform.system})
      eternal-terminal
      ;
    # leaving as an example - moved to github.com/mcgilly17/Mosaic
    # vimPlugins =
    #   prev.vimPlugins
    #   // {
    #     eyeliner-nvim = prev.vimPlugins.eyeliner-nvim.overrideAttrs (oldAttrs: {
    #       version = "2024-08-09";
    #       src = final.fetchFromGitHub {
    #         owner = "jinh0";
    #         repo = "eyeliner.nvim";
    #         rev = "7385c1a29091b98ddde186ed2d460a1103643148";
    #         hash = "sha256-PyCcoSC/LeJ/Iuzlm5gd/0lWx8sBS50Vhe7wudgZzqM=";
    #       };
    #     });
    #   };

    # NOTE: Cant get this to work as the cargoHash is still set to the 0.40.1 versions
    # and there isnt a new one yet. If anyone understands how to overcome this, please
    # let me know!

    # zellij = prev.zellij.overrideAttrs (oldAttrs: {
    #   src = final.fetchFromGitHub {
    #     owner = "zellij-org";
    #     repo = "zellij";
    #     rev = "d76c4e5e49430414acd94b3270145ce0ca99d0ed";
    #     hash = "sha256-rn4steY8psI18Ktcpk61cz/1q2Q43owhTjc+8AqkEiw=";
    #   };
    # });
  };
}
