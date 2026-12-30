_: {
  flake.nixosModules = {
    workstation = {pkgs, ...}: {
      environment.systemPackages = [pkgs.waypipe];
    };

    # NOTE: openssh on 2222 for waypipe (Tailscale SSH lacks -R forwarding),
    # reachable only over the tailnet
    solModule = _: {
      services.openssh = {
        enable = true;
        ports = [2222];
        openFirewall = false;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = true;
        };
      };
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [2222];
    };

    lunaModule = _: {
      services.openssh = {
        enable = false;
        ports = [2222];
        settings = {
          PermitRootLogin = "without-password";
          PasswordAuthentication = true;
        };
      };
    };

    server = _: {
      services.openssh = {
        # WARN:ssh enabled, reachable only over the tailnet
        enable = true;
        ports = [2222];
        openFirewall = false;
        # Kept here instead of persisting /etc/ssh, which would hide sshd_config
        hostKeys = [
          {
            path = "/persist/etc/ssh/ssh_host_ed25519_key";
            type = "ed25519";
          }
        ];
        settings = {
          PermitRootLogin = "without-password";
          PasswordAuthentication = true;
        };
      };
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [2222];
    };
  };
}
