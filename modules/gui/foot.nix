{
  config,
  pkgs,
  ...
}: {
  programs.foot = {
    enable = true;
    settings = {
      main = {
        pad = "10x10";
      };
      scrollback = {
        # Search scrollback history with ctrl-shift-r
        lines = 100000;
        multiplier = 8.0;
      };
      csd = {
        preferred = "none";
        size = "0";
      };
    };
  };
}
