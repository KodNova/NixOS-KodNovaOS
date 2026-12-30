_: {
  flake.nixosModules.workstation = {pkgs, ...}: let
    # Voice input loads prebuilt native libs that nixpkgs leaves unpatched:
    # koffi.node (FFI) and transcribe-cpp's ggml libs need libstdc++, which
    # Electron's Node does not provide, and the Vulkan backend needs libvulkan.
    # Same fix nixpkgs already applies to node-pty.
    t3code = pkgs.t3code.override {
      t3code-unwrapped = pkgs.t3code.unwrapped.overrideAttrs (old: {
        postFixup =
          (old.postFixup or "")
          + ''
            for lib in \
              "$out"/libexec/t3code/node_modules/.pnpm/@koromix+koffi-linux-x64@*/node_modules/@koromix/koffi-linux-x64/linux_x64/koffi.node \
              "$out"/libexec/t3code/node_modules/.pnpm/@transcribe-cpp+linux-x64-*/node_modules/@transcribe-cpp/*/*.so; do
              patchelf --add-rpath ${pkgs.lib.makeLibraryPath [pkgs.stdenv.cc.cc.lib pkgs.vulkan-loader]} "$lib"
            done
          '';
      });
    };
  in {
    environment.systemPackages = [
      pkgs.opencode
      pkgs.opencode-desktop
      pkgs.claude-code
      pkgs.codex
      # T3 bundles its own gh, but only on its own PATH
      pkgs.gh
      # Wrap T3 so its git calls use ~/.ssh/t3Key however it is launched
      (pkgs.symlinkJoin {
        name = "t3code-${t3code.version}";
        inherit (t3code) version meta;
        paths = [t3code];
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

  # T3 runs here without a desktop, used from the other machines over Tailscale
  flake.nixosModules.server = {
    pkgs,
    lib,
    ...
  }: {
    environment.systemPackages = [
      pkgs.opencode
      pkgs.claude-code
      pkgs.codex
      pkgs.gh
      pkgs.t3code
    ];

    users.users.kodnova.linger = true; # start at boot, not at login
    systemd.user.services.t3code = {
      description = "T3 Code server";
      wantedBy = ["default.target"];
      unitConfig.ConditionUser = "kodnova";
      environment = {
        # Agents need the same commands as a normal shell
        PATH = lib.mkForce "/run/wrappers/bin:/etc/profiles/per-user/%u/bin:/run/current-system/sw/bin";
        GIT_SSH_COMMAND = "ssh -i ~/.ssh/t3Key -o IdentitiesOnly=yes";
      };
      serviceConfig = {
        # NOTE: not a store path, so a rebuild doesn't stop running agents
        ExecStart = "/run/current-system/sw/bin/t3 serve --host 0.0.0.0 --port 3773 /repos";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [3773];
  };
}
