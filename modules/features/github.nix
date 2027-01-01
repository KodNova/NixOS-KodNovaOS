# GitHub login for kodnova on every machine. gh, T3 Code and the coding agents
# all read gh's hosts.yml, so one token in secrets/common.yaml covers them all.
# To replace the token, see Docs/Secrets.md.
_: {
  flake.nixosModules.kodnova = {config, ...}: let
    hostsFile = config.sops.templates."gh-hosts.yml".path;
  in {
    sops.secrets.github-token = {};

    # Rendered into /run at boot, so the token never reaches /nix/store
    sops.templates."gh-hosts.yml" = {
      owner = "kodnova";
      content = ''
        github.com:
            git_protocol: ssh
            user: KodNova
            oauth_token: ${config.sops.placeholder.github-token}
            users:
                KodNova:
                    oauth_token: ${config.sops.placeholder.github-token}
      '';
    };

    my.users.kodnova.home = {config, ...}: {
      programs.gh = {
        enable = true;
        settings.git_protocol = "ssh";
        # git uses SSH keys here
        gitCredentialHelper.enable = false;
      };
      xdg.configFile."gh/hosts.yml".source =
        config.lib.file.mkOutOfStoreSymlink hostsFile;
    };
  };
}
