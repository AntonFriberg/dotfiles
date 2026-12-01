{
  lib,
  pkgs,
  ...
}: let
  fish_start_logic = ''
    case $- in
      *i*)
        if [ -z "''${BASH_EXECUTION_STRING:-}" ] \
          && [ "$(ps --no-header --pid="$PPID" --format=comm 2>/dev/null)" != "fish" ] \
          && [ -x "$HOME/.nix-profile/bin/fish" ]; then
          export PATH="$HOME/.nix-profile/bin:$PATH"
          exec "$HOME/.nix-profile/bin/fish"
        fi
        ;;
    esac
  '';
in {
  # Add packages
  home.packages = lib.mkMerge [
    (with pkgs; [
      aws-signing-helper
      clickhouse
    ])
  ];

  # Bash configuration
  # Workaround since chsh -s is not persisted on company laptop
  home.file = {
    ".bashrc".text = fish_start_logic;
    ".zshrc".text = fish_start_logic;
  };

  # Use host OpenSSH for GSSAPIKeyExchange support required at work, while
  # keeping Nix's up-to-date gitFull configured to invoke /usr/bin/ssh.
  # https://github.com/nix-community/home-manager/issues/4763#issuecomment-1986996921
  programs.git.settings.core.sshCommand = "/usr/bin/ssh";
  programs.ssh.package = lib.mkForce pkgs.emptyDirectory;
}
