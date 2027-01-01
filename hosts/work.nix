{...}: {
  imports = [
    ../modules/work
  ];

  # Work laptop HiDPI internal display scaling
  wayland.windowManager.niri.settings._children = [
    {
      output = {
        _args = ["eDP-1"];
        scale = 1.5;
      };
    }
  ];
}
