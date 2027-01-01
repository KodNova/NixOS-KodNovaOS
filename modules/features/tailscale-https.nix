_: {
  # HTTPS for apps on this machine, only over Tailscale, which also gets and
  # renews the certificate. To remove an app, delete its line. This repo is public,
  # so list ports only, never app names.
  flake.nixosModules.tailscale-https = {
    config,
    lib,
    ...
  }: let
    # HTTPS port = the app's own port on 127.0.0.1
    apps = {
      "443" = 80;
      "3000" = 3000;
      "2283" = 2283;
      "5055" = 5055;
    };
    serve = port: "${lib.getExe config.services.tailscale.package} serve --https=${port}";
  in {
    systemd.services.tailscale-https = {
      description = "Serve apps over HTTPS on Tailscale";
      after = ["tailscaled.service" "tailscaled-autoconnect.service"];
      wants = ["tailscaled.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = lib.mapAttrsToList (port: app: "${serve port} --bg http://127.0.0.1:${toString app}") apps;
        # Tailscale remembers the settings, so turn them off when this changes
        ExecStop = map (port: "-${serve port} off") (lib.attrNames apps);
        # It waits forever if HTTPS is off in the Tailscale admin settings
        TimeoutStartSec = 60;
      };
    };
  };
}
