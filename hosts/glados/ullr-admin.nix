# Keeps the hosted Ullr admin (OrbStack, admin-app/deploy/compose.yaml) on the
# code in its checkout. A container runs the code it was built from, so after a
# `git pull` the admin kept serving the old build until someone rebuilt it by
# hand. This rebuilds once main's HEAD differs from the last commit it built.
#
# It never pulls: that would need SSH keys in a launchd agent. A pull is still
# by hand; the rebuild after it isn't.
#
# Logs: ~/Library/Logs/ullr-admin-rebuild.log.
{ config, pkgs, ... }:
let
  inherit (config.users.users.michael) home;
  checkout = "${home}/Projects/ullr-maps/admin-app";
  builtFile = "${home}/.local/state/ullr-admin/built-commit";
  # OrbStack's CLI, outside nix
  docker = "/usr/local/bin/docker";
in
{
  launchd.user.agents.ullr-admin-rebuild = {
    path = [
      pkgs.git
      pkgs.coreutils
    ];
    script = ''
      set -eu
      cd ${checkout}
      head=$(git rev-parse HEAD)
      [ "$head" = "$(cat ${builtFile} 2>/dev/null)" ] && exit 0
      # Guests get main as committed, never a feature branch or uncommitted edits
      [ "$(git symbolic-ref --quiet --short HEAD)" = main ] || exit 0
      git diff --quiet HEAD || exit 0
      echo "$(date '+%F %T') building $head"
      ${docker} compose -f deploy/compose.yaml up -d --build
      mkdir -p "$(dirname ${builtFile})"
      echo "$head" > ${builtFile}
    '';
    serviceConfig = {
      StartInterval = 300;
      RunAtLoad = true;
      StandardOutPath = "${home}/Library/Logs/ullr-admin-rebuild.log";
      StandardErrorPath = "${home}/Library/Logs/ullr-admin-rebuild.log";
    };
  };
}
