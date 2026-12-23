_: {
  flake.nixosModules.workstation = {pkgs, ...}: {
    environment.systemPackages = [pkgs.bitwarden-desktop pkgs.proton-pass];
  };
}
