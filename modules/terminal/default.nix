{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./ai.nix
    ./fish.nix
    ./git.nix
    ./kubernetes.nix
    ./mise.nix
    ./ssh.nix
  ];

  # Add packages
  home.packages = lib.mkMerge [
    (with pkgs; [
      alejandra
      bandwhich
      choose
      claude-code
      claude-code-router
      docker-compose
      doggo
      fd
      git-crypt
      gitk
      glances
      go-migrate
      httpie
      ipcalc
      jira-cli-go
      jq
      mmv
      ncdu
      ouch
      radeontop
      rclone
      ripgrep
      tealdeer
      uv
      yq-go
      yt-dlp
    ])
  ];

  # Default gitk to the Nord theme
  home.sessionVariables.GITK_THEME = "nord";

  # Allow fontconfig to discover fonts and configurations installed through home.packages
  fonts.fontconfig.enable = true;

  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;

  programs.micro = {
    enable = true;
    settings = {
      backup = false;
      colorscheme = "nord-16"; # installed via below
      mkparents = true;
    };
  };

  xdg.configFile."micro/colorschemes/nord-16.micro".source = "${pkgs.fetchFromGitHub {
    owner = "KiranWells";
    repo = "micro-nord-tc-colors";
    rev = "132e847cb02ee20bfae566212d0358f0f98313cb";
    sha256 = "m1qOvnfOCE8itE/LkDWeZ7yyIUXcAlAvw8FPWZeGfvw="; # nix flake prefetch github:KiranWells/micro-nord-tc-colors/132e847cb02ee20bfae566212d0358f0f98313cb
  }}/colorschemes/nord-16.micro";

  programs.fzf = {
    enable = true;
    # Keybindings are provided by fishPlugins.fzf-fish; keep FZF_DEFAULT_OPTS for Stylix colors.
    enableFishIntegration = false;
  };

  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
    enableGitIntegration = true;
    nix-direnv.enable = true;
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    git = true;
    icons = "auto";
    extraOptions = [
      "--group-directories-first"
      "--header"
    ];
  };

  programs.btop = {
    enable = true;
    settings = {
      vim_keys = true;
    };
  };

  programs.bat = {
    enable = true;
    extraPackages = with pkgs.bat-extras; [
      batman
      batgrep
      batwatch
    ];
    config = {
      italic-text = "never";
      # Show line numbers, Git modifications and file header (but no grid)
      style = "numbers,changes,header,grid";
      # Add mouse scrolling support in less (does not work with older
      # versions of "less").
      pager = "less -FR";
      # Use "gitignore" highlighting for ".ignore" files
      map-syntax = [".ignore:.gitignore" "*.jenkinsfile:Groovy"];
    };
  };
}
