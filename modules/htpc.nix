_: {
  # Living room PC: logs in by itself and is managed remotely.
  # The desktop is a separate module, picked in fleet.nix.
  flake.nixosModules.htpc = _: {
    services = {
      # Plex is installed by hand (see Docs/Installation.md)
      flatpak.enable = true;

      # Managed only over Tailscale SSH, as root
      tailscale = {
        # NOTE: put there by hand at install, only read on the first login
        authKeyFile = "/persist/tailscale-authkey";
        extraUpFlags = ["--ssh"];
      };
    };

    # Nobody has a password here; Tailscale SSH is the way in
    users.allowNoPasswordLogin = true;

    programs.dconf.profiles.user.databases = [
      {
        settings = {
          # With no password, a locked or logged out screen can't be reopened
          "org/gnome/desktop/lockdown" = {
            disable-lock-screen = true;
            disable-log-out = true;
            disable-user-switching = true;
          };
          # Asleep, it can't be reached over SSH. Can be changed in Settings.
          "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";
        };
      }
    ];
  };
}
