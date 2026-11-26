{ config, lib, pkgs, ... }:

let
  repo = "${config.home.homeDirectory}/.config/home-manager";

  # Repo dirs whose files are linked into $HOME. The links point at the repo
  # checkout rather than the store so Omarchy migrations can edit them in place.
  repoLinkedDirs = {
    "dotfiles/hypr" = ".config/hypr";
    "dotfiles/app-launchers" = ".local/share/applications";
  };

  linkRepoDir = src: dst:
    lib.mapAttrs'
      (name: _: lib.nameValuePair "${dst}/${name}" {
        source = config.lib.file.mkOutOfStoreSymlink "${repo}/${src}/${name}";
      })
      (lib.filterAttrs (_: type: type == "regular") (builtins.readDir ./${src}));
in
{
  imports = [
    ./common.nix
    # ./programs/dropbox.nix
    ./programs/mattermost.nix
    ./programs/todoist.nix
    ./programs/uhk-agent.nix
  ];

  home.username = "jedi";
  home.homeDirectory = "/home/jedi";
  home.stateVersion = "25.11";

  # Arch has no /run/opengl-driver, so Nix-built GUI apps find no GL drivers.
  # Creating the symlink needs root: run `sudo non-nixos-gpu-setup` after a switch
  # that changes the drivers derivation (activation warns when it does).
  targets.genericLinux.gpu.enable = true;

  # Personal Rex server as a systemd user service. Lingering is enabled for this
  # account, so it runs from boot. The Tailscale node is Rex's own, separate from
  # tailscaled; enroll it once via the link in `rex server status`. Changing the
  # hostname creates a new node that must be enrolled again.
  services.rex = {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "minisforum-rex";
    };
  };

  home.packages = with pkgs; [
    google-chrome
    ticktick
    (pkgs.writeShellScriptBin "hyprland-workspace-layout-cycle" (builtins.readFile ./scripts/hyprland-workspace-layout-cycle.sh))
    (pkgs.writeShellScriptBin "hm-adopt" ''
      set -euo pipefail
      repo=${lib.escapeShellArg repo}
      linked_dirs=(${lib.escapeShellArgs (lib.mapAttrsToList (src: dst: "${src}:${dst}") repoLinkedDirs)})
      ${builtins.readFile ./scripts/hm-adopt.sh}
    '')
  ];

  home.file = lib.concatMapAttrs linkRepoDir repoLinkedDirs;
}
