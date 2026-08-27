{
  # keep-sorted start block=yes
  desktop = {
    enable = [
      # keep-sorted start
      "audio"
      "bluetooth"
      "development"
      "fish"
      "gui"
      "hyprland"
      "networkmanager"
      "performance"
      "splash"
      "tui"
      "xdg"
      # keep-sorted end
    ];
    disable = [];
  };
  server = {
    enable = [
      "zfs"
    ];
    disable = [
      "gui"
    ];
  };
  # keep-sorted end
}
