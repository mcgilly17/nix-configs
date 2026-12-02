### FreeCAD + its MCP server for Claude Code
{ pkgs, specialArgs, ... }:
let
  inherit (specialArgs.myVars.users) michael;

  # The FreeCAD addon and the uvx MCP server must stay on the same release.
  freecadMcpVersion = "0.1.33";
  freecadMcp = pkgs.fetchFromGitHub {
    owner = "neka-nat";
    repo = "freecad-mcp";
    rev = "v${freecadMcpVersion}";
    hash = "sha256-WdQmclRIo+WxQqwe8oonG09Q6fFpVkm7Xy8WBgGGXCc=";
  };
in
{
  homebrew.casks = [ "freecad" ];

  home-manager.users.${michael.username} = {
    # Mod dir is versioned by FreeCAD minor release - bump v1-1 with the cask.
    # The addon keeps its settings (Auto-Start Server) in the parent dir, so
    # the read-only store link is fine.
    home.file."Library/Application Support/FreeCAD/v1-1/Mod/FreeCADMCP".source =
      "${freecadMcp}/addon/FreeCADMCP";

    # Talks XML-RPC to the addon on 127.0.0.1:9875: start it from the
    # FreeCAD MCP workbench (or tick Auto-Start Server once).
    programs.claude-code.mcpServers.freecad = {
      command = "uvx";
      args = [ "freecad-mcp==${freecadMcpVersion}" ];
    };
  };
}
