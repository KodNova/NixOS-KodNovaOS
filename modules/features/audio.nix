_: let
  pipewire = {
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    security.rtkit.enable = true;
  };
in {
  flake.nixosModules = {
    workstation = {pkgs, ...}: {
      imports = [pipewire];
      environment.systemPackages = [pkgs.pavucontrol];
    };
    htpc = pipewire;
  };
}
