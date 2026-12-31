_: {
  # HTTPS for the homepage container on port 80, only over Tailscale, which
  # also gets and renews the certificate.
  # NOTE: when the homepage goes away, delete this file and its line in fleet.nix
  flake.nixosModules.homepage = {
    config,
    lib,
    ...
  }: let
    serve = "${lib.getExe config.services.tailscale.package} serve --https=443";
  in {
    systemd.services.homepage-https = {
      description = "Serve the homepage over HTTPS on Tailscale";
      after = ["tailscaled.service" "tailscaled-autoconnect.service"];
      wants = ["tailscaled.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${serve} --bg http://127.0.0.1:80";
        # Tailscale remembers the setting, so turn it off when this is removed
        ExecStop = "${serve} off";
        # It waits forever if HTTPS is off in the Tailscale admin settings
        TimeoutStartSec = 60;
      };
    };
  };
}
