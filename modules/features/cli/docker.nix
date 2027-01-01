_: let
  docker = {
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
in {
  flake.nixosModules = {
    server = docker;
    solModule = docker;
  };
}
