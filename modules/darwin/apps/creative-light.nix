{ specialArgs, ... }:
let
  inherit (specialArgs.myVars.users) michael;
in
{
  imports = [ ./freecad.nix ];

  ### Creative applications
  homebrew = {
    casks = [
      "adobe-creative-cloud" # For installing Lightroom
      "affinity" # Photo, Designer and Publisher in one app
      "figma"
      "solidcraft" # Parametric CAD with a built-in MCP server
    ];
  };

  # Bundled CLI tracks the installed app. Bridges to the running app when
  # Preferences > Assistant > "Let AI agents connect" is on, else headless.
  home-manager.users.${michael.username}.programs.claude-code.mcpServers.solidcraft = {
    command = "/Applications/SolidCraft.app/Contents/MacOS/solidcraft-cli";
    args = [ "mcp" ];
  };
}
