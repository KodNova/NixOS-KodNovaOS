{inputs, ...}: {
  flake.nixosModules = {
    base = {pkgs, ...}: {
      #NOTE: Zen is a flatpak. firefox is just a fallback.
      programs.firefox.enable = true;
      environment.systemPackages = [pkgs.qbittorrent];
    };

    # Not in nixpkgs. Updates with the other flake inputs.
    workstation = {pkgs, ...}: {
      environment.systemPackages = [
        inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.helium
      ];
    };
  };
}
