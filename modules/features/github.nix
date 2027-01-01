# GitHub access for kodnova on every machine. T3 Code pushes and pulls with
# t3-key (used in devtools.nix). Pull requests need github-token, which gh,
# T3 Code and the coding agents all read from gh's hosts.yml.
# To replace either one, see Docs/Secrets.md.
_: {
  flake.nixosModules.kodnova = {config, ...}: let
    hostsFile = config.sops.templates."gh-hosts.yml".path;
  in {
    sops.secrets = {
      github-token = {};
      t3-key.owner = "kodnova";
    };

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
