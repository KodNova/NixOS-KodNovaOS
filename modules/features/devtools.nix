_: {
  flake.nixosModules.workstation = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.opencode
      pkgs.opencode-desktop
      pkgs.claude-code
      pkgs.codex
      # Wrap T3 so its git calls use ~/.ssh/t3Key however it is launched
      (pkgs.symlinkJoin {
        name = "t3code-${pkgs.t3code.version}";
        inherit (pkgs.t3code) version meta;
        paths = [pkgs.t3code];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          # Every entry point; the glob skips the dot-prefixed -wrapped files
          for bin in $out/bin/*; do
            wrapProgram "$bin" \
              --set GIT_SSH_COMMAND "ssh -i ~/.ssh/t3Key -o IdentitiesOnly=yes"
          done
        '';
      })
    ];
  };
}
