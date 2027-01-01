_: {
  flake.nixosModules = {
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

    server = {config, ...}: {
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
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };
      # The same keys that may unlock the disks at boot
      users.users.kodnova.openssh.authorizedKeys.keys = config.boot.initrd.network.ssh.authorizedKeys;
    };
  };
}
