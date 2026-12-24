_: {
  # `nix develop` gives the tools for editing secrets/ (see Docs/Secrets.md)
  perSystem = {pkgs, ...}: {
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [
        sops
        age
        ssh-to-age
        mkpasswd
      ];
    };
  };
}
