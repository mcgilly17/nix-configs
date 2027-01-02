{ config, ... }:
{
  # Don't install with nix, this doesn't work. Only use homebrew
  # packages = [pkgs.karabiner-elements];

  # Linked to the repo, not the store: Karabiner must be able to write karabiner.json.
  xdg.configFile."karabiner".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/dots/users/michael/darwin/karabiner-elements";
}
