_: {
  # Desktop popup when nixos-unstable has a newer version of these packages
  # than this system was built with. Checks after login, then daily.
  flake.nixosModules.workstation = {
    config,
    lib,
    pkgs,
    ...
  }: let
    watched = ["t3code" "niri" "noctalia"];

    # Runs against nixos-unstable; prints "name: old -> new" for each newer one
    findNewer = ''
      pkgs: let
        installed = ${lib.generators.toPretty {} (lib.genAttrs watched (name: pkgs.${name}.version))};
        check = name: let
          old = builtins.getAttr name installed;
          new = (builtins.getAttr name pkgs).version;
        in
          if builtins.compareVersions new old > 0
          then [(name + ": " + old + " -> " + new)]
          else [];
      in
        builtins.concatStringsSep "\n" (builtins.concatMap check (builtins.attrNames installed))
    '';

    updateNotify = pkgs.writeShellApplication {
      name = "update-notify";
      runtimeInputs = [config.nix.package pkgs.libnotify];
      text = ''
        newer=$(nix eval --raw \
          github:NixOS/nixpkgs/nixos-unstable#legacyPackages.${pkgs.stdenv.hostPlatform.system} \
          --apply ${lib.escapeShellArg findNewer})
        if [ -n "$newer" ]; then
          notify-send --app-name="Nix updates" "Package updates available" "$newer"
        fi
      '';
    };
  in {
    my.home.systemd.user = {
      services.update-notify = {
        Unit.Description = "Check nixpkgs for new versions of watched packages";
        Service = {
          Type = "oneshot";
          ExecStart = lib.getExe updateNotify;
        };
      };
      timers.update-notify = {
        Unit.Description = "Check for watched package updates daily";
        Timer = {
          OnStartupSec = "5min";
          OnUnitActiveSec = "1d";
        };
        Install.WantedBy = ["timers.target"];
      };
    };
  };
}
