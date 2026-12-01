{
  config,
  pkgs,
  ...
}: {
  programs.alacritty = {
    enable = true;
    settings = {
      terminal = {
        shell.program = "${config.home.homeDirectory}/.nix-profile/bin/fish";
      };
      window = {
        padding = {
          x = 12;
          y = 12;
        };
        decorations = "none";
      };
      scrolling.history = 100000;
    };
  };
}
