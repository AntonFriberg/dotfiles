{
  lib,
  nixpkgs,
  ...
}: {
  home = let
    user = "antonfr";
  in {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = "26.05";
    sessionVariables = {
      # Set default applications
      SHELL = "$HOME/.nix-profile/bin/fish";
      TERMINAL = "alacritty";
      VISUAL = "vim";
      EDITOR = "micro";
      BROWSER = "chromium";
      PAGER = "less";
      # Set XDG directories
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_BIN_HOME = "$HOME/.local/bin";
      XDG_LIB_HOME = "$HOME/.local/lib";
      XDG_CACHE_HOME = "$HOME/.cache";
      # Respect XDG directories
      DOCKER_CONFIG = "$HOME/.config/docker";
      LESSHISTFILE = "-"; # Disable less history
      # Python config
      PYTHONDONTWRITEBYTECODE = "true";
      PIP_REQUIRE_VIRTUALENV = "true";
      POETRY_VIRTUALENVS_IN_PROJECT = "true";
      # SSH Agent
      SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent";
    };
    sessionPath = [
      "$XDG_CACHE_HOME/.bun/bin"
      "$XDG_BIN_HOME"
    ];
    # Make sure systemd user services from ~/.nix-profile are linked where non-NixOS systemd sees them.
    activation.linkSystemd = let
      inherit (lib) hm;
    in
      hm.dag.entryBetween ["reloadSystemd"] ["installPackages" "linkGeneration"] ''
        systemd_user_dir="$HOME/.config/systemd/user"
        nix_systemd_dir="$HOME/.nix-profile/share/systemd/user"

        run mkdir -p "$systemd_user_dir"

        # 1. Remove links previously created from ~/.nix-profile/share/systemd/user/
        # without touching Home Manager-managed units or /dev/null masks.
        for link in "$systemd_user_dir"/*; do
          [ -L "$link" ] || continue
          case "$(readlink "$link")" in
            "$nix_systemd_dir"/*)
              run rm -f "$link"
              ;;
          esac
        done

        # 2. Link current nix-profile user units without clobbering HM-managed units or masks.
        if [ -d "$nix_systemd_dir" ]; then
          for unit in "$nix_systemd_dir"/*; do
            [ -f "$unit" ] || [ -L "$unit" ] || continue
            target="$systemd_user_dir/$(basename "$unit")"
            if [ ! -e "$target" ] && [ ! -L "$target" ]; then
              run ln -s "$unit" "$target"
            fi
          done
        fi
      '';
  };

  programs.home-manager.enable = true;

  # Pin flake:nixpkgs and <nixpkgs> to this flake's locked input so `comma`
  # and `nix shell/run nixpkgs#...` evaluate offline from the local store.
  nix = {
    registry.nixpkgs.flake = nixpkgs;
    nixPath = ["nixpkgs=${nixpkgs}"];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  # Ease usage on non-NixOS installations
  targets.genericLinux = {
    enable = true;
    gpu.enable = true; # GPU driver integration for non-NixOS systems
  };

  # Automatically (re)start/stop and changed services when activating home-manager configuration
  systemd.user.startServices = true;

  xdg.configFile."environment.d/envvars.conf".text = ''
    PATH="$HOME/.nix-profile/bin:$PATH"
  '';
}
