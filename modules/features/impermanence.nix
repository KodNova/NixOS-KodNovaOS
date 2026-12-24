{inputs, ...}: {
  flake.nixosModules.impermanence = {
    config,
    lib,
    utils,
    ...
  }: let
    device = config.my.rootDevice;
    deviceUnit = "${utils.escapeSystemdPath device}.device";
  in {
    imports = [
      inputs.impermanence.nixosModules.impermanence
    ];

    options.my.rootDevice = lib.mkOption {
      type = lib.types.str;
      default = "/dev/mapper/crypt1";
      description = "Btrfs device holding @ and @blank. @ is reset on every boot.";
    };

    config.boot.initrd.systemd.services.rollback = {
      description = "Rollback BTRFS root subvolume to a blank snapshot";
      wantedBy = ["initrd.target"];
      after = [deviceUnit];
      requires = [deviceUnit];
      before = ["sysroot.mount"];
      unitConfig.DefaultDependencies = "no";
      serviceConfig.Type = "oneshot";
      script = ''
        mkdir -p /btrfs_tmp
        mount -o subvol=/ ${device} /btrfs_tmp

        if [[ -e /btrfs_tmp/@blank ]]; then
            # Delete any nested subvolumes inside @ first
            btrfs subvolume list -o /btrfs_tmp/@ | cut -f9- -d' ' | \
              while read subvol; do
                btrfs subvolume delete "/btrfs_tmp/$subvol"
              done

            # Delete @ itself
            btrfs subvolume delete /btrfs_tmp/@

            # Restore from blank
            btrfs subvolume snapshot /btrfs_tmp/@blank /btrfs_tmp/@
        fi

        umount /btrfs_tmp
      '';
    };
  };
}
