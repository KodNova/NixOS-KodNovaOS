_: {
  flake.nixosModules.server = {
    pkgs,
    config,
    lib,
    ...
  }: {
    virtualisation.docker.enable = true;

    users.users = lib.mapAttrs (_: _: {extraGroups = ["docker"];}) config.my.users;
    environment.systemPackages = [pkgs.docker-compose];

    my.home = {
      programs.lazydocker.enable = true;
    };
  };

  flake.nixosModules.solModule = {
    pkgs,
    config,
    lib,
    ...
  }: {
    virtualisation.docker.enable = true;

    users.users = lib.mapAttrs (_: _: {extraGroups = ["docker"];}) config.my.users;
    environment.systemPackages = [pkgs.docker-compose];

    my.home = {
      programs.lazydocker.enable = true;
    };
  };
}
