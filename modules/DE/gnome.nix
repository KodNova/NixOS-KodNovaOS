_: {
  flake.nixosModules.gnome = _: {
    services = {
      displayManager.gdm.enable = true;
      desktopManager.gnome.enable = true;
      # Its "done" marker is wiped on boot, so it would run every time
      gnome.gnome-initial-setup.enable = false;
    };
  };
}
