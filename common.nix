{ config, pkgs, ... }:

let
  vars = {
    HOME = config.home.homeDirectory;
  };
  inject = names: path:
    builtins.replaceStrings
      (map (n: "@${n}@") names)
      (map (n: vars.${n}) names)
      (builtins.readFile path);
in
{
  imports = [
    ./programs/autojump.nix
    ./programs/direnv.nix
    ./programs/drawio.nix
    ./programs/epdfinfo.nix
    ./programs/git.nix
    ./programs/rex.nix
    ./programs/starship.nix
    ./programs/zsh.nix
  ];


  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    (pkgs.writeShellApplication {
      name = "supernote-upgrade-tailscale";
      runtimeInputs = [
        pkgs.android-tools
        pkgs.coreutils
        pkgs.curl
        pkgs.jq
      ];
      text = builtins.readFile ./scripts/supernote-upgrade-tailscale.sh;
    })
    pkgs.android-tools
    pkgs.cachix
    pkgs.cloc
    pkgs.devenv
    pkgs.dig
    pkgs.elmPackages.elm
    pkgs.elmPackages.elm-format
    pkgs.elmPackages.elm-language-server
    pkgs.elmPackages.elm-review
    pkgs.fd
    pkgs.fswatch
    pkgs.gh
    pkgs.gnupg
    pkgs.gnuplot
    pkgs.graphviz
    pkgs.imagemagick
    pkgs.jq
    pkgs.mermaid-cli
    pkgs.nixfmt
    pkgs.neovim
    pkgs.nodejs
    pkgs.opencode
    pkgs.python3
    pkgs.retry
    pkgs.ripgrep
    pkgs.screen
    pkgs.shellcheck
    pkgs.tree
    pkgs.watch
    pkgs.watchexec
    pkgs.wget
    pkgs.yarn
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    ".claude/CLAUDE.md".source = ./dotfiles/AGENTS.md;
    ".claude-personal/CLAUDE.md".source = ./dotfiles/AGENTS.md;
    ".codex/AGENTS.md".source = ./dotfiles/AGENTS.md;
    ".codex-personal/AGENTS.md".source = ./dotfiles/AGENTS.md;
    ".config/ghostty/config.ghostty".text = inject [ "HOME" ] ./dotfiles/config.ghostty;
    ".hushlogin".text = "";
  };

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
