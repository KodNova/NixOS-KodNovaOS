_: {
  flake.nixosModules.zpmModule = {
    lib,
    config,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    networking = {
      hostName = "zpm";
      networkmanager.enable = true;
    };

    boot = {
      loader = {
        systemd-boot.enable = true;
        systemd-boot.configurationLimit = 7;
        efi.canTouchEfiVariables = true;
      };

      initrd = {
        # e1000e is the network card
        availableKernelModules = ["xhci_pci" "ahci" "nvme" "usbhid" "sd_mod" "e1000e"];
        kernelModules = [];

        # The disk passphrase can also be typed over SSH
        network = {
          enable = true;
          ssh = {
            enable = true;
            port = 2223;
            # NOTE: made by hand with ssh-keygen before the first rebuild. It ends
            # up on the unencrypted boot partition, so never use it elsewhere.
            hostKeys = ["/persist/etc/ssh/initrd_ssh_host_ed25519_key"];
            authorizedKeys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILcG+76OzpxIYDw08vAUchLg3FPAVHpZehT3rgIVrB33"
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIqc7wLfqoiZh+PgjiU7cgHKZNmVuoOGJmssd2g6HzgS"
            ];
          };
        };
        systemd = {
          network.networks."10-wired" = {
            matchConfig.Name = "en*";
            networkConfig.DHCP = "yes";
          };
          # Only asks for the passphrase, no shell
          users.root.shell = "/bin/systemd-tty-ask-password-agent";
        };

        # One typed passphrase opens all three; nothing is stored on the machine.
        # A missing hard drive only delays boot by the timeout.
        luks.devices = {
          "crypt1".device = "/dev/disk/by-id/nvme-eui.002538d61141ea07-part2";
          "crypt-hdd2" = {
            device = "/dev/disk/by-id/ata-WDC_WD20EZRZ-00Z5HB0_WD-WCC4M6PN8U5K-part1";
            crypttabExtraOpts = ["x-systemd.device-timeout=30s"];
          };
          "crypt-hdd4" = {
            device = "/dev/disk/by-id/ata-WDC_WD40EFAX-68JH4N0_WD-WX61DC9K7AL7-part1";
            crypttabExtraOpts = ["x-systemd.device-timeout=30s"];
          };
        };
      };
      kernelModules = ["kvm-intel"];
      extraModulePackages = [];
    };

    # Containers keep their data on the pool. Without it Docker doesn't start, so
    # they never write to an empty folder.
    systemd.services.docker.unitConfig.RequiresMountsFor = ["/mnt/pool1"];

    fileSystems = {
      "/" = {
        device = "/dev/mapper/crypt1";
        fsType = "btrfs";
        options = ["subvol=@" "compress=zstd" "noatime"];
      };
      "/nix" = {
        device = "/dev/mapper/crypt1";
        fsType = "btrfs";
        options = ["subvol=@nix" "compress=zstd" "noatime"];
      };
      "/persist" = {
        device = "/dev/mapper/crypt1";
        fsType = "btrfs";
        options = ["subvol=@persist" "compress=zstd" "noatime"];
        neededForBoot = true;
      };
      "/repos" = {
        device = "/dev/mapper/crypt1";
        fsType = "btrfs";
        options = ["subvol=@repos" "compress=zstd" "noatime"];
      };
      "/boot" = {
        device = "/dev/disk/by-id/nvme-eui.002538d61141ea07-part1";
        fsType = "vfat";
        options = ["fmask=0077" "dmask=0077"];
      };

      # HDD pool (2TB + 4TB). Either member device works for mounting.
      "/mnt/pool1" = {
        device = "/dev/mapper/crypt-hdd4";
        fsType = "btrfs";
        options = ["subvol=@pool1" "compress=zstd" "noatime" "nofail" "x-systemd.device-timeout=60s"];
      };
      "/mnt/pool1-snapshots" = {
        device = "/dev/mapper/crypt-hdd4";
        fsType = "btrfs";
        options = ["subvol=@snapshots" "compress=zstd" "noatime" "nofail" "x-systemd.device-timeout=60s"];
      };
    };

    swapDevices = [];

    services.fstrim = {
      enable = true;
      interval = "weekly";
    };

    zramSwap = {
      enable = true;
      memoryPercent = 20;
    };

    system.stateVersion = "25.11";

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.intel.updateMicrocode =
      lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
