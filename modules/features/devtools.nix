_: {
  flake.nixosModules.workstation = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.opencode
      pkgs.opencode-desktop
      # Wrap T3 so its git calls use ~/.ssh/t3Key however it is launched
      (pkgs.symlinkJoin {
        name = "t3code";
        paths = [pkgs.t3code];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          for bin in t3code-desktop t3; do
            wrapProgram $out/bin/$bin \
              --set GIT_SSH_COMMAND "ssh -i ~/.ssh/t3Key -o IdentitiesOnly=yes"
          done
        '';
      })
      pkgs.claude-code
    ];
  };
}
