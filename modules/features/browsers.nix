{inputs, ...}: {
  flake.nixosModules = {
    workstation = {pkgs, ...}: {
      #NOTE: Zen is a flatpak. firefox is just a fallback.
      programs.firefox.enable = true;

      environment.systemPackages = [
        pkgs.qbittorrent
        # Not in nixpkgs. Updates with the other flake inputs.
        inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.helium
      ];
    };

    htpc = _: {
      programs.firefox.enable = true;
    };
  };
}
