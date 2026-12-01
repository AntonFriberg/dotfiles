{
  config,
  lib,
  pkgs,
  pkgs-stable,
  spicetify,
  ...
}: {
  imports = [
    ./chrome.nix
    ./firefox.nix
    ./foot.nix
    ./vscode.nix
    ./mpv.nix
    ./niri.nix
    ./stylix.nix
  ];

  xdg.mimeApps = let
    browser = ["chromium-browser.desktop"];
    pdf = ["org.gnome.Papers.desktop"];
    media = ["mpv.desktop"];
  in {
    enable = true;
    defaultApplications = {
      "text/html" = browser;
      "x-scheme-handler/http" = browser;
      "x-scheme-handler/https" = browser;
      "x-scheme-handler/about" = browser;
      "x-scheme-handler/unknown" = browser;
      "application/pdf" = pdf;
      "inode/directory" = ["org.gnome.Nautilus.desktop"];
      "video/mp4" = media;
      "video/x-matroska" = media;
      "video/webm" = media;
      "audio/mpeg" = media;
      "audio/flac" = media;
    };
  };

  # Ensure HM can replace any pre-existing unmanaged mimeapps.list
  xdg.configFile."mimeapps.list".force = true;

  # Add packages
  home.packages = lib.mkMerge [
    (with pkgs; [
      # antigravity # Currently not working, I am not using it that much
      github-copilot-app
      grim
      papers
      slurp
      # spotify
      swaybg
      wdisplays
    ])
  ];

  # Spotify client
  programs.spicetify = let
    spicePkgs = spicetify.legacyPackages.${pkgs-stable.stdenv.hostPlatform.system};
  in {
    enable = true;
    spotifyPackage = pkgs-stable.spotify;
    wayland = true; # Solve ugly blue decorations due to wayland issues
    theme = spicePkgs.themes.text;
    colorScheme = "Nord";
    # enabledExtensions = with spicePkgs.extensions; [
    #   adblock
    #   hidePodcasts
    #   shuffle # shuffle+ (special characters are sanitized out of extension names)
    # ];
    # enabledCustomApps = with spicePkgs.apps; [
    #   newReleases
    #   ncsVisualizer
    # ];
    # enabledSnippets = with spicePkgs.snippets; [
    #   rotatingCoverart
    #   pointer
    # ];
  };
}
