{...}: {
  imports = [
    ../modules/work
  ];

  # Work laptop HiDPI internal display scaling
  programs.niri.settings.outputs = {
    "eDP-1".scale = 1.5;
  };
}
