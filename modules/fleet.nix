{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations = {
    sol = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        self.nixosModules.solModule
        self.nixosModules.base
        self.nixosModules.home-manager
        self.nixosModules.kodnova
        self.nixosModules.workstation
        self.nixosModules.impermanence
        self.nixosModules.gaming
        self.nixosModules.noctalia
        # self.nixosModules.hyprland
        self.nixosModules.niri
      ];
    };

    luna = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t14-amd-gen1
        self.nixosModules.lunaModule
        self.nixosModules.base
        self.nixosModules.home-manager
        self.nixosModules.kodnova
        self.nixosModules.workstation
        self.nixosModules.impermanence
        self.nixosModules.noctalia
        # self.nixosModules.hyprland
        self.nixosModules.niri
      ];
    };

    zpm = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        self.nixosModules.zpmModule
        self.nixosModules.base
        self.nixosModules.home-manager
        self.nixosModules.kodnova
        self.nixosModules.server
        self.nixosModules.tailscale-https
        self.nixosModules.impermanence
      ];
    };

    kino = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        self.nixosModules.kinoModule
        self.nixosModules.base
        self.nixosModules.home-manager
        self.nixosModules.tv
        self.nixosModules.htpc
        self.nixosModules.gnome
        self.nixosModules.impermanence
      ];
    };
  };
}
