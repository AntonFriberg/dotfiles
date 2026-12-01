{
  config,
  pkgs,
  # pkgs-stable,
  ...
}: {
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;
      extensions = with pkgs.vscode-extensions; [
        arcticicestudio.nord-visual-studio-code
        bmalehorn.vscode-fish
        charliermarsh.ruff
        pkief.material-icon-theme
        esbenp.prettier-vscode
        jnoortheen.nix-ide
        mhutchie.git-graph
        ms-python.python
        ms-python.vscode-pylance
        ms-vscode-remote.remote-ssh
        redhat.vscode-yaml
        tamasfe.even-better-toml
      ];
      userSettings = {
        "[dockercompose]" = {"editor.defaultFormatter" = "redhat.vscode-yaml";};
        "[json]" = {"editor.defaultFormatter" = "esbenp.prettier-vscode";};
        "[nix]" = {"editor.defaultFormatter" = "jnoortheen.nix-ide";};
        "[python]" = {"editor.defaultFormatter" = "charliermarsh.ruff";};
        "[yaml]" = {"editor.defaultFormatter" = "redhat.vscode-yaml";};
        "nix.enableLanguageServer" = true;
        "nix.formatterPath" = "${pkgs.alejandra}/bin/alejandra";
        "nix.serverPath" = "${pkgs.nixd}/bin/nixd";
        "editor.copyWithSyntaxHighlighting" = false;
        "editor.fontFamily" = "'${config.stylix.fonts.monospace.name}', 'monospace', monospace";
        "editor.minimap.enabled" = false;
        "editor.renderWhitespace" = "boundary";
        "editor.rulers" = [80 120];
        "extensions.ignoreRecommendations" = true;
        "files.insertFinalNewline" = true;
        "files.trimTrailingWhitespace" = true;
        "keyboard.dispatch" = "keyCode";
        "python.analysis.typeCheckingMode" = "basic";
        "python.languageServer" = "Pylance";
        "python.terminal.shellIntegration.enabled" = false;
        "terminal.integrated.defaultProfile.linux" = "fish-nix";
        "terminal.integrated.enableKittyKeyboardProtocol" = false;
        "terminal.integrated.fontFamily" = config.stylix.fonts.monospace.name;
        "terminal.integrated.initialHint" = false;
        "terminal.integrated.profiles.linux" = {
          "fish-nix" = {
            "path" = "${pkgs.fish}/bin/fish";
            "icon" = "terminal-linux";
          };
        };
        "terminal.integrated.shellIntegration.decorationsEnabled" = "never";
        "terminal.integrated.shellIntegration.enabled" = false;
        "terminal.integrated.stickyScroll.enabled" = false;
        "terminal.integrated.suggest.enabled" = false;
        "window.titleBarStyle" = "custom";
        "window.zoomLevel" = 1;
        "workbench.colorTheme" = "Nord";
        "workbench.iconTheme" = "material-icon-theme";
        "workbench.sideBar.location" = "right";
      };
    };
  };
}
