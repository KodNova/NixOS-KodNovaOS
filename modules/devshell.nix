_: {
  # `nix develop` gives the tools for editing secrets/ (see Docs/Secrets.md)
  perSystem = {pkgs, ...}: let
    # Asks for the editing key (hidden, never on disk or in shell history)
    # and opens a secrets file with sops. The key only lives in this process.
    edit-secrets = pkgs.writeShellApplication {
      name = "edit-secrets";
      runtimeInputs = [pkgs.sops];
      text = ''
        file="''${1:-secrets/common.yaml}"
        if [ -z "''${SOPS_AGE_KEY:-}" ]; then
          read -rsp "Paste your sops key (AGE-SECRET-KEY-1...): " SOPS_AGE_KEY
          echo
          export SOPS_AGE_KEY
        fi
        exec sops "$file"
      '';
    };
  in {
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [
        edit-secrets
        sops
        age
        ssh-to-age
        mkpasswd
      ];
      shellHook = ''
        echo "Secrets: run 'edit-secrets' (or 'edit-secrets secrets/<file>.yaml')"
      '';
    };
  };
}
