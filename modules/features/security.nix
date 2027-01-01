_: {
  flake.nixosModules = {
    base = _: {
      services = {
        tailscale.enable = true;
      };
    };

    workstation = {pkgs, ...}: {
      environment.systemPackages = [pkgs.veracrypt];
    };

    solModule = {
      networking.firewall = {
        enable = true;
        # NOTE: 5173 is vite web dev, 3000 is for nextjs
        allowedTCPPorts = [
          5173
          3000
        ];
      };
    };

    lunaModule = {
      networking.firewall = {
        enable = true;
        checkReversePath = "loose"; # NOTE: for using tailscale ext servers
        # NOTE: 5173 is vite web dev, 3000 is for nextjs
        allowedTCPPorts = [
          5173
          3000
        ];
      };
    };

    zpmModule = {
      # SSH is only reachable over the tailnet, so join it on the first boot
      services.tailscale = {
        # NOTE: put there by hand at install, only read on the first login
        authKeyFile = "/persist/tailscale-authkey";
        extraUpFlags = ["--ssh"];
      };

      networking.firewall = {
        enable = true;
        # Docker opens its published ports itself, so they aren't covered here
        allowedTCPPorts = [32400];
        # Tailscale's access rules decide who can reach what over the tailnet
        trustedInterfaces = ["tailscale0"];
      };
    };
  };
}
