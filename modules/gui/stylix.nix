{
  config,
  pkgs,
  ...
}: {
  stylix = {
    enable = true;
    # Both home-manager and stylix track master; silence minor release-tag lag.
    enableReleaseChecks = false;
    # Explicitly enable only used targets so Stylix does not write configs or
    # autostart entries for unused apps (KDE, GNOME Shell, Blender, Vencord, gdu)
    # and leaves DMS, VS Code, Spicetify, Micro, and host Qt untouched.
    autoEnable = false;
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
        package = pkgs.ibm-plex;
        name = "IBM Plex Sans";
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
      alacritty.enable = true;
      bat.enable = true;
      btop.enable = true;
      firefox = {
        enable = true;
        profileNames = ["dev-edition-default"];
        firefoxGnomeTheme.enable = true;
      };
      fish.enable = true;
      font-packages.enable = true;
      fontconfig.enable = true;
      foot.enable = true;
      fuzzel.enable = true;
      fzf.enable = true;
      ghostty.enable = true;
      gtk.enable = true;
      k9s.enable = true;
      mpv.enable = true;
      swaylock.enable = true;
      x11.enable = true;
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
