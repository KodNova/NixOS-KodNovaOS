# Per-machine passwords and groups. The accounts are in modules/users/.
_: {
  flake.nixosModules = {
    solModule = {
      users.users.kodnova = {
        # WARN: placeholder password
        hashedPassword = "$y$j9T$aK/y4/XGb2iKqAEyjyXI70$yLczsgiS6cWz/U6JMlPHa2OVyYTnY52hmOGBx8s42cB";
        extraGroups = ["networkmanager" "wheel" "scanner" "lp" "libvirtd" "video" "render" "input"];
      };
    };

    lunaModule = {
      users.users.kodnova = {
        # WARN: placeholder password
        hashedPassword = "$y$j9T$aK/y4/XGb2iKqAEyjyXI70$yLczsgiS6cWz/U6JMlPHa2OVyYTnY52hmOGBx8s42cB";
        extraGroups = ["networkmanager" "wheel" "lp" "libvirtd" "video" "render"];
      };
    };

    zpmModule = {
      users.users.kodnova = {
        # WARN: placeholder password
        hashedPassword = "$y$j9T$aK/y4/XGb2iKqAEyjyXI70$yLczsgiS6cWz/U6JMlPHa2OVyYTnY52hmOGBx8s42cB";
        extraGroups = ["networkmanager" "wheel" "docker" "lp" "libvirtd" "video" "render"];
      };
    };
  };
}
