{mkTarget, ...}:
mkTarget "xdg" {
  description = "Common interfaces for desktop environments";
  includes = ["handlr" "termfilepickers"];

  nixos = _: {
    environment.pathsToLink = ["/share/applications" "/share/xdg-desktop-portal"];
  };

  hm = {pkgs, ...}: {
    xdg = {
      enable = true;
      userDirs.enable = true;
      mimeApps.enable = true;
      autostart.enable = true;
    };

    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-wlr
      ];
      config.common.default = [
        "wlr"
        "gtk"
      ];
    };

    persist.directories = [
      # keep-sorted start
      "Documents"
      "Downloads"
      "Music"
      "Pictures"
      "Projects"
      "Videos"
      # keep-sorted end
    ];
  };
}
