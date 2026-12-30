{inputs, ...}: {
  flake.nixosModules = {
    base = {pkgs, ...}: {
      environment.systemPackages = [pkgs.qbittorrent];
    };

    workstation = {pkgs, ...}: {
      #NOTE: Zen is a flatpak. firefox is just a fallback.
      programs.firefox.enable = true;

      # Not in nixpkgs. Updates with the other flake inputs.
      environment.systemPackages = [
        inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.helium
      ];
    };

    htpc = _: {
      programs.firefox.enable = true;
    };
  };
}
