_: {
  # Names and emails are set per person in modules/users/
  flake.nixosModules.base = {pkgs, ...}: {
    environment.systemPackages = [pkgs.git pkgs.lazygit];
  };
}
