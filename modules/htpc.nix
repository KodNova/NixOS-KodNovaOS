_: {
  # Boots straight into Plex, fullscreen, with no desktop behind it.
  # The machine picks the user with services.cage.user.
  flake.nixosModules.htpc = {
    lib,
    pkgs,
    ...
  }: let
    plex = "tv.plex.PlexDesktop";

    # Plex is installed by hand (see Docs/Installation.md), so wait for it
    startPlex = pkgs.writeShellApplication {
      name = "start-plex";
      runtimeInputs = [pkgs.flatpak pkgs.dbus];
      text = ''
        # Lets the portal open the sign-in browser on this screen
        dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY || true

        until flatpak info ${plex} >/dev/null 2>&1; do
          sleep 10
        done
        exec flatpak run ${plex}
      '';
    };
  in {
    services = {
      cage = {
        enable = true;
        program = lib.getExe startPlex;
      };
      flatpak.enable = true;

      # Managed only over Tailscale SSH, as root
      tailscale = {
        # NOTE: put there by hand at install, only read on the first login
        authKeyFile = "/persist/tailscale-authkey";
        extraUpFlags = ["--ssh"];
      };
    };

    # Reopen Plex if it is closed or crashes
    systemd.services."cage-tty1".serviceConfig = {
      Restart = "always";
      RestartSec = 2;
    };

    # Nobody has a password here; Tailscale SSH is the way in
    users.allowNoPasswordLogin = true;

    # Flatpak needs a portal. Plex sign-in opens the browser through it.
    xdg.portal = {
      enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
      config.common.default = ["gtk"];
    };

    hardware.graphics.enable = true;
    fonts.enableDefaultPackages = true;
  };
}
