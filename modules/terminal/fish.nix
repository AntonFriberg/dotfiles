{
  lib,
  pkgs,
  ...
}: {
  programs.fish = {
    enable = true;
    plugins = [
      {
        name = "tide";
        src = pkgs.fishPlugins.tide.src;
      }
      {
        name = "sponge";
        src = pkgs.fishPlugins.sponge.src;
      }
      {
        name = "puffer";
        src = pkgs.fishPlugins.puffer.src;
      }
      {
        name = "forgit";
        src = pkgs.fishPlugins.forgit.src;
      }
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "bang-bang";
        src = pkgs.fetchFromGitHub {
          owner = "oh-my-fish";
          repo = "plugin-bang-bang";
          rev = "816c66df34e1cb94a476fa6418d46206ef84e8d3";
          sha256 = "0dx4z0mmrwfkg8qh1yis75vwf69ng51m3icsiiw7k2cwc02mg76z";
        };
      }
    ];
    functions = {
      # Preserve PATH for Nix binaries under sudo without breaking sudo flags (-u, -i, etc.)
      sudo = ''
        if test (count $argv) -gt 0; and not string match -q -- '-*' $argv[1]
          command sudo --preserve-env=PATH env $argv
        else
          command sudo --preserve-env=PATH $argv
        end
      '';
      # Custom function for sourcing .env files
      envsource = ''
        for file in $argv
          while read -l line
            string match -rq '^\s*(#|$)' -- $line; and continue
            set -l item (string split -m 1 '=' -- $line)
            set -gx $item[1] (string trim --chars=\'\" -- $item[2])
            echo "Exported key $item[1]"
          end < $file
        end
      '';
      ssht = ''
        # Set the remote server's address
        set remote_server $argv[1]

        # Export the terminal info to a temporary file
        set tmp_file (mktemp)
        infocmp > $tmp_file

        # Transfer the terminfo file to the remote server
        scp $tmp_file $remote_server:/tmp/

        # Set the name for the remote temporary file
        set remote_tmp_file "/tmp/"(basename $tmp_file)

        # Load the terminfo on the remote server
        ssh $remote_server "tic -x $remote_tmp_file"

        # Clean up temporary files
        rm $tmp_file
        ssh $remote_server "rm $remote_tmp_file"

        echo "Terminfo for $TERM transferred and installed on $remote_server"
      '';
    };
    shellAliases = {
      update = "sudo apt update";
      upgrade = "sudo apt upgrade";
      hmu = "nix flake update --flake ~/.config/home-manager";
      hms = lib.mkDefault "home-manager switch --flake ~/.config/home-manager";
      hmgc = "nix-collect-garbage --delete-older-than 30d";
      hmo = "hmgc && nix store optimise";
      bandwhich = "sudo ${pkgs.bandwhich}/bin/bandwhich";
      ktemplate = "kubectl create --dry-run=client -o yaml";
      k = "kubectl";
      sopsedit = "env TMPDIR=\"$XDG_RUNTIME_DIR\" sops --input-type binary --output-type binary";
      sopscat = "sops decrypt --input-type binary --output-type binary";
    };
    shellInit = ''
      # Disable help message
      set -g fish_greeting

      # Source native Nix Fish profile once (avoids spawning bash via fenv)
      if not set -q __ETC_PROFILE_NIX_SOURCED; and test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
          source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
      end

      # Load decrypted sops secrets in pure Fish once per session
      set -l secrets_env "$HOME/.config/sops-nix/secrets/rendered/secrets.env"
      if not set -q __sops_secrets_loaded; and test -f $secrets_env
          while read -l line
              string match -rq '^\s*(#|$)' -- $line; and continue
              set -l item (string split -m 1 '=' -- $line)
              set -gx $item[1] (string trim --chars=\'\" -- $item[2])
          end < $secrets_env
          set -gx __sops_secrets_loaded 1
      end
    '';
    interactiveShellInit = ''
      # Declaratively bootstrap Tide prompt on fresh machines without manual setup
      if not set -q tide_left_prompt_items; and functions -q tide
          tide configure --auto \
              --style=Lean \
              --prompt_colors='16 colors' \
              --show_time='24-hour format' \
              --lean_prompt_height='Two lines' \
              --prompt_connection=Disconnected \
              --prompt_spacing=Compact \
              --icons='Many icons' \
              --transient=No
      end
    '';
  };
}
