_: {
  flake.nixosModules = {
    workstation = {config, ...}: {
      environment.persistence."/persist" = {
        hideMounts = false;
        directories = [
          "/etc/nixos"
          "/var/log"
          "/var/lib/bluetooth"
          "/var/lib/nixos"
          "/var/lib/systemd"
          "/etc/NetworkManager/system-connections"
          "/var/lib/NetworkManager"
          "/etc/secureboot"
          "/var/db/sudo"
          "/srv"
          "/var/lib/tailscale"
          "/var/lib/flatpak"
          "/etc/ssh"
        ];
        files = [
          "/etc/machine-id"
        ];

        users.${config.my.username} = {
          directories = [
            "Downloads"
            "Music"
            "Pictures"
            "Documents"
            "Videos"
            "scripts"

            #flatpak & nix & AppImage
            ".local/share/flatpak"
            ".cache/flatpak"
            ".local/state/nix"
            ".cache/nix"
            "AppImages"
            ".cache/appimage-run"
            ".var/app"

            #zen
            ".zen"
            ".cache/zen"

            #helium
            {
              directory = ".config/net.imput.helium";
              mode = "0700";
            }
            ".cache/net.imput.helium"

            #bitwarden & proton pass
            {
              directory = ".config/Bitwarden";
              mode = "0700";
            }
            {
              directory = ".config/Proton Pass";
              mode = "0700";
            }

            #TeamSpeak
            ".ts3client"
            ".config/TeamSpeak"
            ".cache/TeamSpeak"

            #opencode
            ".config/opencode"
            ".cache/opencode"
            ".local/share/opencode"
            ".local/share/opentui"
            ".local/state/opencode"

            #claude-code
            {
              directory = ".claude";
              mode = "0700";
            }
            ".cache/claude-cli-nodejs"

            #codex
            {
              directory = ".codex";
              mode = "0700";
            }

            #t3code
            {
              directory = ".t3";
              mode = "0700";
            }
            ".config/t3code-v2"
            ".cache/t3code"

            #gh (login record; the token itself is in the keyring)
            {
              directory = ".config/gh";
              mode = "0700";
            }

            #lazygit
            ".local/state/lazygit"
            ".config/lazygit"

            #discord
            ".config/discord"

            #vlc
            ".config/vlc"

            #zed
            ".config/zed"
            ".cache/zed"
            ".local/share/zed"

            #zellij
            ".config/zellij"
            ".cache/zellij"

            #thunderbird
            {
              directory = ".thunderbird";
              mode = "0700";
            }
            ".cache/thunderbird"

            #Signal
            ".config/Signal"

            #syncthing
            ".config/syncthing"

            #firefox
            ".config/mozilla"

            #noctalia
            ".config/noctalia"
            ".local/state/noctalia"

            #tealdeer(tldr)
            ".cache/tealdeer"

            #fastfetch
            ".cache/fastfetch"

            #starship
            ".cache/starship"

            #dolphin
            ".cache/dolphin"

            #dev
            #pnpm
            ".cache/pnpm"
            #cargo
            ".cargo"

            {
              directory = ".gnupg";
              mode = "0700";
            }
            {
              directory = ".ssh";
              mode = "0700";
            }
            {
              directory = ".local/share/keyrings";
              mode = "0700";
            }
          ];
          files = [
            ".zsh_history"
            #claude-code
            ".claude.json"
          ];
        };
      };
    };

    gaming = {config, ...}: {
      environment.persistence."/persist" = {
        users.${config.my.username} = {
          directories = [
            #steam
            ".steam"
            ".local/share/Steam"
            ".config/heroic"

            #X4
            ".config/EgoSoft"

            #eco & valhiem
            ".config/unity3d"
          ];
        };
      };
    };

    server = {config, ...}: {
      environment.persistence."/persist" = {
        hideMounts = false;
        directories = [
          "/etc/nixos"
          "/var/log"
          "/var/lib/bluetooth"
          "/var/lib/nixos"
          "/var/lib/systemd"
          "/etc/NetworkManager/system-connections"
          "/var/lib/NetworkManager"
          "/etc/secureboot"
          "/var/db/sudo"
          "/srv"
          "/var/lib/tailscale"
          "/var/lib/flatpak"
          "/etc/ssh"
        ];
        files = [
          "/etc/machine-id"
        ];

        users.${config.my.username} = {
          directories = [
            "Downloads"
            "Music"
            "Pictures"
            "Documents"
            "Videos"
            "scripts"

            #flatpak & nix & AppImage
            ".local/share/flatpak"
            ".cache/flatpak"
            ".local/state/nix"
            ".cache/nix"
            "AppImages"
            ".cache/appimage-run"
            ".var/app"

            #opencode
            ".config/opencode"
            ".cache/opencode"
            ".local/share/opencode"
            ".local/share/opentui"
            ".local/state/opencode"

            #lazygit
            "./local/state/lazygit"
            ".config/lazygit"

            #syncthing
            ".config/syncthing"

            #firefox
            ".config/mozilla"

            #fastfetch
            ".cache/fastfetch"

            #starship
            ".cache/starship"

            #dev
            #pnpm
            ".cache/pnpm"
            #cargo
            ".cargo"

            {
              directory = ".gnupg";
              mode = "0700";
            }
            {
              directory = ".ssh";
              mode = "0700";
            }
            {
              directory = ".local/share/keyrings";
              mode = "0700";
            }
          ];
          files = [
            ".zsh_history"
          ];
        };
      };
    };

    solModule = {config, ...}: {
      environment.persistence."/persist" = {
        users.${config.my.username} = {
          directories = [];
        };
      };
    };

    lunaModule = {config, ...}: {
      environment.persistence."/persist" = {
        users.${config.my.username} = {
          directories = [];
        };
      };
    };

    zpmModule = {config, ...}: {
      environment.persistence."/persist" = {
        users.${config.my.username} = {
          directories = [];
        };
      };
    };
  };
}
