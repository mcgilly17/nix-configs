_: {
  ### Creative applications - creative-light plus the heavier suites
  imports = [ ./creative-light.nix ];

  homebrew = {
    casks = [
      "autodesk-fusion" # Autodesk CAD Software
      "affinity-designer"
      "affinity-publisher"
    ];
  };
}
