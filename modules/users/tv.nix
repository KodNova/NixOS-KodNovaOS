# Living room account: logs in by itself, no password, no sudo.
_: {
  flake.nixosModules.tv = {pkgs, ...}: {
    my.users.tv = {};

    users.users.tv = {
      isNormalUser = true;
      description = "tv";
      hashedPassword = "!"; # no password can match
      extraGroups = ["networkmanager" "video" "render" "input"];
      shell = pkgs.zsh;
    };
  };
}
