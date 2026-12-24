_: {
  flake.nixosModules.kinoModule = {
    lib,
    config,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    networking = {
      hostName = "kino";
      networkmanager.enable = true;
    };

    services.displayManager.autoLogin = {
      enable = true;
      user = "tv";
    };

    boot = {
      loader = {
        systemd-boot.enable = true;
        systemd-boot.configurationLimit = 7;
        efi.canTouchEfiVariables = true;
      };
      # WARN: guesses; compare with nixos-generate-config on the real machine
      initrd.availableKernelModules = ["xhci_pci" "ahci" "nvme" "usb_storage" "usbhid" "sd_mod"];
    };

    # Not encrypted, so it can start without a passphrase.
    # The labels are set by disko/kino.nix.
    my.rootDevice = "/dev/disk/by-label/kino";

    fileSystems = {
      "/" = {
        device = config.my.rootDevice;
        fsType = "btrfs";
        options = ["subvol=@" "compress=zstd" "noatime"];
      };
      "/nix" = {
        device = config.my.rootDevice;
        fsType = "btrfs";
        options = ["subvol=@nix" "compress=zstd" "noatime"];
      };
      "/persist" = {
        device = config.my.rootDevice;
        fsType = "btrfs";
        options = ["subvol=@persist" "compress=zstd" "noatime"];
        neededForBoot = true;
      };
      "/boot" = {
        device = "/dev/disk/by-label/KINOBOOT";
        fsType = "vfat";
        options = ["fmask=0077" "dmask=0077"];
      };
    };

    swapDevices = [];

    services.fstrim = {
      enable = true;
      interval = "weekly";
    };

    zramSwap = {
      enable = true;
      memoryPercent = 50;
    };

    system.stateVersion = "25.11";

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    # CPU brand not known yet; only the matching one is used
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
