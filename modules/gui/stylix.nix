{
  config,
  pkgs,
  ...
}: {
  stylix = {
    enable = true;
    # Both home-manager and stylix track master; silence minor release-tag lag.
    enableReleaseChecks = false;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/nord.yaml";

    cursor = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };

    icons = {
      enable = true;
      package = pkgs.nordzy-icon-theme;
      dark = "Nordzy-dark";
      light = "Nordzy";
    };

    fonts = {
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      sansSerif = {
        package = pkgs.inter;
        name = "Inter";
      };
      monospace = {
        package = pkgs.nerd-fonts.hack;
        name = "Hack Nerd Font";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sizes = {
        applications = 11;
        desktop = 10;
        popups = 11;
        terminal = 12;
      };
    };

    targets = {
      # Preserve interactive ~/.config/dms/settings.json (already configured with Nord)
      dank-material-shell.enable = false;
      # Avoid GNOME Shell extension/autostart clutter under Niri; dconf is set explicitly below
      gnome.enable = false;
      # Keep official Nord VS Code extension theme
      vscode.enable = false;
      # Keep spicetify's dedicated text/Nord theme
      spicetify.enable = false;
      # Stylix only sets `simple` for micro; preserve nord-16 truecolor theme
      micro.enable = false;
      # Avoid setting global QT_PLUGIN_PATH on Ubuntu, which breaks host Qt apps like polkit-kde-agent
      qt.enable = false;
      firefox = {
        profileNames = ["dev-edition-default"];
        firefoxGnomeTheme.enable = true;
      };
    };
  };

  # Ensure GTK 3 & 4 explicitly prefer dark mode (overrides stale settings.ini values)
  gtk = {
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  # Replace stale unmanaged GTK settings.ini files created before HM managed GTK
  xdg.configFile = {
    "gtk-3.0/settings.ini".force = true;
    "gtk-4.0/settings.ini".force = true;
  };

  # Sync dconf so xdg-desktop-portal-{gnome,gtk}, libadwaita, Electron, and Chromium match Stylix
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = config.gtk.theme.name;
    icon-theme = config.stylix.icons.dark;
    cursor-theme = config.stylix.cursor.name;
    cursor-size = config.stylix.cursor.size;
    font-name = "${config.stylix.fonts.sansSerif.name} ${toString config.stylix.fonts.sizes.applications}";
    document-font-name = "${config.stylix.fonts.serif.name} ${toString (config.stylix.fonts.sizes.applications - 1)}";
    monospace-font-name = "${config.stylix.fonts.monospace.name} ${toString config.stylix.fonts.sizes.applications}";
  };
}
