{
  pkgs,
  lib,
  config,
  ...
}: let
  # Unsplash glacier wallpaper (Unsplash License) + darkened variant for swaylock
  wallpaper = pkgs.fetchurl {
    name = "wallpaper-glacier.jpeg";
    url = "https://unsplash.com/photos/id_Rjz1bsoI/download?force=true";
    hash = "sha256-+OEs33OFwrJ7EsFtu5ej1mND7hkmU1euQoaYTgkUOvE=";
  };

  wallpaperDark =
    pkgs.runCommand "wallpaper-glacier-dark.jpeg" {
      nativeBuildInputs = [pkgs.imagemagick];
    } ''
      magick ${wallpaper} -modulate 65,95,100 -quality 92 jpeg:$out
    '';
in {
  home.packages = lib.mkMerge [
    (with pkgs; [
      playerctl
    ])
  ];

  programs.dank-material-shell = {
    enable = true;
  };

  wayland.windowManager.niri = let
    # 1. Download the raw script
    niri-python-script = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/heyoeyo/niri_tweaks/2756205fd3938e9a3dbea13dadb23ff3b8051f64/niri_tile_to_n.py";
      sha256 = "1zrp33mdiimrz7xdmm59vaial165zh2dspk6cl8lw60x07hk6r7h"; # Find the hash by running: nix-prefetch-url <url>
    };
    # 2. Create a clean wrapper that runs it with Python
    niri-tile-to-n = pkgs.writeShellScriptBin "niri-tile-to-n" ''
      exec ${pkgs.python3}/bin/python3 ${niri-python-script} "$@"
    '';
    dmsIpc = args: ["dms" "ipc"] ++ args;
  in {
    enable = true;
    settings = {
      cursor = {
        xcursor-theme = config.stylix.cursor.name;
        xcursor-size = config.stylix.cursor.size;
      };

      environment = {
        # Critical for Electron apps like VSCode
        NIXOS_OZONE_WL = "1";
        # Some apps need this
        MOZ_ENABLE_WAYLAND = "1";
        # Use GTK3 platform plugin for Qt apps without overriding global QT_PLUGIN_PATH
        QT_QPA_PLATFORMTHEME = "gtk3";
        XCURSOR_THEME = config.stylix.cursor.name;
        XCURSOR_SIZE = toString config.stylix.cursor.size;
        # Disable DMS polkit
        DMS_DISABLE_POLKIT = "1";
        # Disable DMS dynamic theming
        DMS_DISABLE_MATUGEN = "1";
      };

      input = {
        keyboard.xkb.layout = "us,se";
        touchpad = {
          tap = {};
          dwt = {};
          natural-scroll = {};
        };
      };

      screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
      prefer-no-csd = {}; # Fix for spotify ugly blue border on wayland

      layout = {
        gaps = 8; # Space between windows

        default-column-width.proportion = 1. / 2.;

        preset-column-widths._children = [
          {proportion = 2. / 3.;}
          {proportion = 1. / 3.;}
          {proportion = 1. / 2.;}
        ];

        preset-window-heights._children = [
          {proportion = 1. / 3.;}
          {proportion = 1. / 2.;}
          {proportion = 2. / 3.;}
        ];

        focus-ring = {
          width = 4;
          active-color = "#81a1c1";
          inactive-color = "#5e81ac";
        };

        tab-indicator = {
          position = "top";
          place-within-column = {};
          width = 8;
          gap = 8;
          gaps-between-tabs = 6;
          corner-radius = 12;
          length._props.total-proportion = 1.0;
          hide-when-single-tab = {};
          active-color = "#88c0d0";
          inactive-color = "#3b4252";
        };
      };

      hotkey-overlay.skip-at-startup = {};

      _children = [
        # Auto-start DMS with niri
        {spawn-at-startup = ["dms" "run"];}
        {spawn-at-startup = ["dbus-update-activation-environment" "--systemd" "--all"];}
        # Needs `sudo apt install --no-install-recommends polkit-kde-agent-1`
        {spawn-at-startup = ["/usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1"];}
        # Set background
        {spawn-at-startup = ["${pkgs.swaybg}/bin/swaybg" "-m" "fill" "--image" "${wallpaper}"];}
        # Needs `sudo apt install swaylock` for PAM authentication on Ubuntu
        {
          spawn-at-startup = [
            "${pkgs.swayidle}/bin/swayidle" # Handles locking of screen if idle
            "-w"
            "timeout"
            "601" # One second after screen lock power off monitors
            "niri msg action power-off-monitors"
            "timeout"
            "600" # After 10 minutes of inactivity lock screen
            "swaylock -f"
            "before-sleep" # On laptop lid close make sure to lock screen
            "swaylock -f"
          ];
        }
        # Do not start scrolling until screen is full
        {spawn-at-startup = ["${niri-tile-to-n}/bin/niri-tile-to-n" "2"];} # Change "2" to your preferred number of tiles

        {
          layer-rule = {
            match._props.namespace = "^wallpaper$";
            place-within-backdrop = true;
          };
        }

        {
          window-rule = {
            geometry-corner-radius = 12;
            clip-to-geometry = true;
          };
        }
        {
          window-rule = {
            match._props.app-id = "org.kde.polkit-kde-authentication-agent-1";
            open-floating = true;
          };
        }
        {
          window-rule = {
            match._props = {
              app-id = "firefox";
              title = "^Picture-in-Picture$";
            };
            open-floating = true;
            default-column-width.fixed = 400;
            default-window-height.fixed = 225;
          };
        }
        # For screencasting
        {
          window-rule = {
            match._props.is-window-cast-target = true;
            focus-ring = {
              active-color = "#bf616a";
              inactive-color = "#bb4551";
            };
            tab-indicator = {
              active-color = "#bf616a";
              inactive-color = "#bb4551";
            };
          };
        }
      ];

      binds = {
        # Show list of important hotkeys
        "Mod+Shift+Slash".show-hotkey-overlay = {};

        # Terminals & Apps
        "Mod+Return".spawn = "foot";
        "Mod+D".spawn = "fuzzel";

        # DMS shell controls
        "Mod+Space" = {
          _props.hotkey-overlay-title = "Toggle Application Launcher";
          spawn = dmsIpc ["spotlight" "toggle"];
        };
        "Mod+N" = {
          _props.hotkey-overlay-title = "Toggle Notification Center";
          spawn = dmsIpc ["notifications" "toggle"];
        };
        "Mod+Comma" = {
          _props.hotkey-overlay-title = "Toggle Settings";
          spawn = dmsIpc ["settings" "toggle"];
        };
        "Mod+P" = {
          _props.hotkey-overlay-title = "Toggle Notepad";
          spawn = dmsIpc ["notepad" "toggle"];
        };
        "Super+Alt+L" = {
          _props.hotkey-overlay-title = "Toggle Lock Screen";
          spawn = dmsIpc ["lock" "lock"];
        };
        "Mod+X" = {
          _props.hotkey-overlay-title = "Toggle Power Menu";
          spawn = dmsIpc ["powermenu" "toggle"];
        };
        "Mod+Alt+N" = {
          _props = {
            allow-when-locked = true;
            hotkey-overlay-title = "Toggle Night Mode";
          };
          spawn = dmsIpc ["night" "toggle"];
        };
        "Mod+V" = {
          _props.hotkey-overlay-title = "Toggle Clipboard Manager";
          spawn = dmsIpc ["clipboard" "toggle"];
        };
        "Mod+S" = {
          _props.hotkey-overlay-title = "Toggle Scratchpad";
          spawn = dmsIpc ["scratchpad" "toggle" ""];
        };
        "Mod+Shift+S" = {
          _props.hotkey-overlay-title = "Move Window to Scratchpad";
          spawn = dmsIpc ["scratchpad" "move" ""];
        };
        "Mod+Ctrl+S" = {
          _props.hotkey-overlay-title = "Restore Window from Scratchpad";
          spawn = dmsIpc ["scratchpad" "restore"];
        };
        "Mod+M" = {
          _props.hotkey-overlay-title = "Toggle Process List";
          spawn = dmsIpc ["processlist" "toggle"];
        };

        # Screenshot (requires grim/slurp)
        "Print".screenshot = {};
        "Mod+Print".screenshot-screen = {};
        "Mod+Shift+Print".screenshot-window = {};

        # Lock screen
        "Mod+L" = {
          _props.allow-when-locked = true;
          spawn = "swaylock";
        };

        # Keyboard layout
        "Alt+Space".switch-layout = "next";

        # Volume control (DMS)
        "XF86AudioRaiseVolume" = {
          _props.allow-when-locked = true;
          spawn = dmsIpc ["audio" "increment" "3"];
        };
        "XF86AudioLowerVolume" = {
          _props.allow-when-locked = true;
          spawn = dmsIpc ["audio" "decrement" "3"];
        };
        "XF86AudioMute" = {
          _props.allow-when-locked = true;
          spawn = dmsIpc ["audio" "mute"];
        };
        "XF86AudioMicMute" = {
          _props.allow-when-locked = true;
          spawn = dmsIpc ["audio" "micmute"];
        };

        # Media keys mapping using playerctl (MPRIS)
        "XF86AudioPlay" = {
          _props.allow-when-locked = true;
          spawn = ["${pkgs.playerctl}/bin/playerctl" "play-pause"];
        };
        "XF86AudioStop" = {
          _props.allow-when-locked = true;
          spawn = ["${pkgs.playerctl}/bin/playerctl" "stop"];
        };
        "XF86AudioPrev" = {
          _props.allow-when-locked = true;
          spawn = ["${pkgs.playerctl}/bin/playerctl" "previous"];
        };
        "XF86AudioNext" = {
          _props.allow-when-locked = true;
          spawn = ["${pkgs.playerctl}/bin/playerctl" "next"];
        };

        # Brightness & touchpad controls (DMS)
        "XF86MonBrightnessUp" = {
          _props.allow-when-locked = true;
          spawn = dmsIpc ["brightness" "increment" "5" ""];
        };
        "XF86MonBrightnessDown" = {
          _props.allow-when-locked = true;
          spawn = dmsIpc ["brightness" "decrement" "5" ""];
        };
        "XF86TouchpadToggle" = {
          _props = {
            allow-when-locked = true;
            repeat = false;
          };
          spawn = ["niri" "msg" "action" "toggle-touchpad"];
        };

        # Layout adjustments
        "Mod+R".switch-preset-column-width = {};
        "Mod+Shift+R".switch-preset-window-height = {};
        "Mod+Shift+Ctrl+R".reset-window-height = {};
        "Mod+F".maximize-column = {};
        "Mod+Shift+F".fullscreen-window = {};
        "Mod+Ctrl+F".expand-column-to-available-width = {};
        "Mod+E".maximize-window-to-edges = {};
        "Mod+C".center-column = {};
        "Mod+Shift+C".center-visible-columns = {};
        "Mod+Z".toggle-window-floating = {};
        "Mod+Shift+Z".switch-focus-between-floating-and-tiling = {};
        "Mod+W".toggle-column-tabbed-display = {};
        "Mod+Minus".set-column-width = "-10%";
        "Mod+Equal".set-column-width = "+10%";
        "Mod+Shift+Minus".set-window-height = "-10%";
        "Mod+Shift+Equal".set-window-height = "+10%";

        # Window Management
        "Mod+O".toggle-overview = {};
        "Mod+Shift+Q".close-window = {};
        "Mod+Left".focus-column-left = {};
        "Mod+Right".focus-column-right = {};
        "Mod+Down".focus-window-down = {};
        "Mod+Up".focus-window-up = {};
        "Mod+Home".focus-column-first = {};
        "Mod+End".focus-column-last = {};
        "Mod+Ctrl+Left".focus-monitor-left = {};
        "Mod+Ctrl+Right".focus-monitor-right = {};
        "Mod+Ctrl+Down".focus-monitor-down = {};
        "Mod+Ctrl+Up".focus-monitor-up = {};
        "Mod+Page_Down".focus-workspace-down = {};
        "Mod+Page_Up".focus-workspace-up = {};

        # Move windows
        "Mod+Shift+Left".move-column-left = {};
        "Mod+Shift+Right".move-column-right = {};
        "Mod+Shift+Down".move-window-down = {};
        "Mod+Shift+Up".move-window-up = {};
        "Mod+Shift+Home".move-column-to-first = {};
        "Mod+Shift+End".move-column-to-last = {};
        "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = {};
        "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = {};
        "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = {};
        "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = {};
        "Mod+Shift+Page_Down".move-column-to-workspace-down = {};
        "Mod+Shift+Page_Up".move-column-to-workspace-up = {};
        "Mod+BracketLeft".consume-or-expel-window-left = {};
        "Mod+BracketRight".consume-or-expel-window-right = {};

        # Workspaces
        "Mod+1".focus-workspace = 1;
        "Mod+2".focus-workspace = 2;
        "Mod+3".focus-workspace = 3;
        "Mod+4".focus-workspace = 4;
        "Mod+5".focus-workspace = 5;
        "Mod+6".focus-workspace = 6;
        "Mod+7".focus-workspace = 7;
        "Mod+8".focus-workspace = 8;
        "Mod+9".focus-workspace = 9;
        "Mod+0".focus-workspace = 10;

        "Mod+Shift+1".move-column-to-workspace = 1;
        "Mod+Shift+2".move-column-to-workspace = 2;
        "Mod+Shift+3".move-column-to-workspace = 3;
        "Mod+Shift+4".move-column-to-workspace = 4;
        "Mod+Shift+5".move-column-to-workspace = 5;
        "Mod+Shift+6".move-column-to-workspace = 6;
        "Mod+Shift+7".move-column-to-workspace = 7;
        "Mod+Shift+8".move-column-to-workspace = 8;
        "Mod+Shift+9".move-column-to-workspace = 9;
        "Mod+Shift+0".move-column-to-workspace = 10;

        # System
        "Ctrl+Alt+Delete".quit = {};

        # Toggle applications such as KVM from taking over keybinds
        "Mod+Escape".toggle-keyboard-shortcuts-inhibit = {};
      };
    };
  };

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "${pkgs.foot}/bin/foot";
        layer = "overlay";
        width = 30;
        font = lib.mkForce "${config.stylix.fonts.sansSerif.name}:weight=bold:size=${toString config.stylix.fonts.sizes.popups}";
        inner-pad = 10;
        lines = 15;
        horizontal-pad = 20;
        vertical-pad = 20;
      };
      border = {
        width = 2;
        radius = 6;
      };
    };
  };

  # Fix file picker and similar issues
  xdg.portal = {
    enable = true;
    config = {
      niri = {
        default = ["gnome" "gtk"];
        "org.freedesktop.impl.portal.Access" = "gtk";
        "org.freedesktop.impl.portal.Notification" = "gtk";
        "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
        "org.freedesktop.impl.portal.FileChooser" = "gtk";
        "org.freedesktop.impl.portal.ScreenCast" = ["gnome"];
        "org.freedesktop.impl.portal.Settings" = ["gnome" "gtk"];
      };
    };
    # xdg-desktop-portal-gnome is added automatically by wayland.windowManager.niri
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  # Swaylock configuration (colors managed by Stylix).
  # Keep package = null so Ubuntu's PAM-enabled /usr/bin/swaylock is used.
  programs.swaylock = {
    enable = true;
    package = null;
    settings = {
      ignore-empty-password = true;
      show-failed-attempts = true;
      image = "${wallpaperDark}";
      show-keyboard-layout = true;
      indicator-caps-lock = true;
      font-size = 40;
      indicator-radius = 100;
      indicator-thickness = 10;
    };
  };

  # Fix keyring issues on ubuntu by stubbing the service
  systemd.user.services.gnome-keyring = {
    Service.ExecStart = lib.mkForce "${pkgs.coreutils}/bin/true";
    Install.WantedBy = lib.mkForce [];
  };
}
