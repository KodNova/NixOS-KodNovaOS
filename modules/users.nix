# Per-machine passwords and groups. The accounts are in modules/users/.
_: {
  flake.nixosModules = {
    solModule = {config, ...}: {
      users.users.kodnova = {
        # decrypted from secrets/common.yaml by sops-nix
        hashedPasswordFile = config.sops.secrets.user-password.path;
        extraGroups = ["networkmanager" "wheel" "scanner" "lp" "libvirtd" "video" "render" "input"];
      };
    };

    lunaModule = {config, ...}: {
      users.users.kodnova = {
        # decrypted from secrets/common.yaml by sops-nix
        hashedPasswordFile = config.sops.secrets.user-password.path;
        extraGroups = ["networkmanager" "wheel" "lp" "libvirtd" "video" "render"];
      };
    };

    zpmModule = {config, ...}: {
      users.users.kodnova = {
        # decrypted from secrets/common.yaml by sops-nix
        hashedPasswordFile = config.sops.secrets.user-password.path;
        extraGroups = ["networkmanager" "wheel" "docker" "lp" "libvirtd" "video" "render"];
      };
    };
  };
}
