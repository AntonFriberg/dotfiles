{
  config,
  lib,
  pkgs,
  pkgs-stable,
  spicetify,
  ...
}: {
  imports = [
    ./alacritty.nix
    ./chrome.nix
    ./firefox.nix
    ./foot.nix
    ./vscode.nix
    # ./hyprland.nix
    ./mpv.nix
    ./ghostty.nix
    ./niri.nix
    ./stylix.nix
  ];

  # Add packages
  home.packages = lib.mkMerge [
    (with pkgs; [
      # antigravity # Currently not working, I am not using it that much
      github-copilot-app
      grim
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
