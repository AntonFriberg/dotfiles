{
  config,
  pkgs,
  ...
}: {
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    systemd.enable = false;
    settings = {
      command = "${config.home.homeDirectory}/.nix-profile/bin/fish";
      cursor-style = "block";
      cursor-style-blink = false;
      shell-integration-features = "no-cursor";
      window-decoration = false;
    };
  };
}
