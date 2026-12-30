{inputs, ...}: {
  flake.nixosModules.home-manager = {
    lib,
    config,
    ...
  }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
    ];

    options.my = {
      # Home-manager settings every user on the machine gets
      home = lib.mkOption {
        type = lib.types.deferredModule;
        default = {};
      };
      # One entry per person, set by their module in modules/users/
      users = lib.mkOption {
        default = {};
        type = lib.types.attrsOf (lib.types.submodule {
          options.home = lib.mkOption {
            type = lib.types.deferredModule;
            default = {};
            description = "Home-manager settings only this user gets.";
          };
        });
      };
    };

    config = {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
      };

      home-manager.users =
        lib.mapAttrs (_: user: {
          imports = [config.my.home user.home];
          home.stateVersion = "25.11";
        })
        config.my.users;
    };
  };
}
