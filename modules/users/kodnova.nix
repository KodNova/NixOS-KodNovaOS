# Everything specific to one person. To add someone, copy this file, change the
# names, and list the new module next to a machine in fleet.nix. A machine can
# have several. Each user also needs a password; see modules/users.nix.
_: {
  flake.nixosModules.kodnova = {pkgs, ...}: {
    users.users.kodnova = {
      isNormalUser = true;
      description = "kodnova";
      shell = pkgs.zsh;
    };

    # Git repos live here on every machine
    systemd.tmpfiles.rules = ["d /repos 0755 kodnova users -"];

    my.users.kodnova.home = {
      programs = {
        git = {
          enable = true;
          settings = {
            user.name = "kodnova";
            user.email = "Dev@KodNova.dev";
            init.defaultBranch = "main";
          };
        };
        jujutsu = {
          enable = true;
          settings = {
            user.name = "kodnova";
            user.email = "Dev@KodNova.dev";
          };
        };

        zsh.shellAliases = {
          repo = "/repos";
          nc = "/repos/NixOS-KodNovaOS";
          fleet = "vim /repos/NixOS-KodNovaOS/modules/fleet.nix";
          keep = "vim /repos/NixOS-KodNovaOS/modules/persist.nix";
          myzsh = "vim /repos/NixOS-KodNovaOS/modules/features/cli/zsh.nix";
          firewall = "vim /repos/NixOS-KodNovaOS/modules/features/security.nix";
        };
      };
    };
  };
}
