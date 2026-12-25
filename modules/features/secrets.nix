{inputs, ...}: {
  flake.nixosModules = {
    base = _: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops = {
        defaultSopsFile = ../../secrets/common.yaml;
        # NOTE: point at /persist directly. Secrets with neededForUsers are
        # decrypted before impermanence's bind mount of /etc/ssh exists.
        age.sshKeyPaths = ["/persist/etc/ssh/ssh_host_ed25519_key"];
        gnupg.sshKeyPaths = [];
      };
    };

    # Workstations (sol, luna) read secrets/common.yaml. To add a machine,
    # see Docs/Secrets.md.
    workstation = _: {
      sops.secrets.user-password.neededForUsers = true;
    };
  };
}
