{ pkgs, ... }:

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
  ];

  home.file = {
    ".local/share/applications" = {
      source = ./dotfiles/app-launchers;
      recursive = true;
    };

    ".config/hypr" = {
      source = ./dotfiles/hypr;
      recursive = true;
    };
  };
}
