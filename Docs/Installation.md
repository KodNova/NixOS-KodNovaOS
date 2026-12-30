# Installation/Deploy Steps

> [!CAUTION] Ensure you have backed up any necessary data before proceeding, as
> this process involves wiping drives.

## sol

> [!NOTE] **`sol`** uses a Btrfs RAID 0 storage pool spanning four SSDs: 2x1TB &
> 2x500GB. (Desktop)

### [sol] 1. Prepare Storage

Before running the partitioner, clear any existing filesystem signatures from
the target drives:

```bash
# Replace /dev/sdX with your actual drive identifiers
wipefs -a /dev/nvme0n1 /dev/sda /dev/sdb /dev/sdc
```

Create the temporary secret file required for encryption:

```bash
echo "yourpassword" > /tmp/secret.txt
```

### [sol] 2. Partitioning with Disko

Execute the Disko command to partition and format your drives.

> [!NOTE] If you encounter an error stating a /tmp file was not found, re-run
> the command 2–3 times.

```bash
nix --extra-experimental-features "nix-command flakes" \
 run github:nix-community/disko -- \
 --mode disko ./disko/sol.nix
```

> [!NOTE] Command to run disko can also be found on
> [github.](https://github.com/nix-community/disko)

### [sol] 3. Verification

Verify that the partitioning was successful. You should see **5 subvolumes**
listed under crypt1:

```bash
lsblk
```

**(Optional)** Verify that the Disk IDs are assigned correctly. Specifically,
ensure that sda is mapped to crypt2.

### [sol] 4. Btrfs Subvolume Setup

First, mount the top-level Btrfs partition:

```bash
mkdir ~/btrfs-tmp
mount -o subvolid=5 /dev/mapper/crypt1 ~/btrfs-tmp
```

Navigate to the mount point and create the blank subvolumes:

```bash
cd ~/btrfs-tmp

# Create the temporary subvolume
btrfs subvolume create @blank-tmp

# Create a read-only snapshot of the blank subvolume
btrfs subvolume snapshot -r @blank-tmp @blank

# Delete the temp subvolume
btrfs subvolume delete @blank-tmp
```

### [sol] 5. System Installation

Run the NixOS installation command. This configuration uses the sol host defined
in your flake.

```bash
sudo nixos-install --no-root-password --flake .#sol
```

> [!NOTE] If running that exact command. Make sure you are in the dir with the
> flake.nix

### [sol] 6. Finalize

Once the installation is complete, unmount your drives and reboot:

```bash
reboot
```

## luna

> [!NOTE] **`luna`** uses a single-disk Btrfs configuration. (Laptop)

### [luna] 1. Prepare Storage

Before running the partitioner, clear any existing filesystem signatures from
the target drives:

```bash
# Replace /dev/sdX with your actual drive identifiers
wipefs -a /dev/sda
```

Create the temporary secret file required for encryption:

```bash
echo "yourpassword" > /tmp/secret.txt
```

### [luna] 2. Partitioning with Disko

Execute the Disko command to partition and format your drives.

> [!NOTE] If you encounter an error stating a /tmp file was not found, re-run
> the command 2–3 times.

```bash
nix --extra-experimental-features "nix-command flakes" \
 run github:nix-community/disko -- \
 --mode disko ./disko/sol.nix
```

> [!NOTE] Command to run disko can also be found on
> [github.](https://github.com/nix-community/disko)

### [luna] 3. Verification

Verify that the partitioning was successful. You should see **4 subvolumes**
listed under crypt1:

```bash
lsblk
```

### [luna] 4. Btrfs Subvolume Setup

First, mount the top-level Btrfs partition:

```bash
mkdir ~/btrfs-tmp
mount -o subvolid=5 /dev/mapper/crypt1 ~/btrfs-tmp
```

Navigate to the mount point and create the blank subvolumes:

```bash
cd ~/btrfs-tmp

# Create the temporary subvolume
btrfs subvolume create @blank-tmp

# Create a read-only snapshot of the blank subvolume
btrfs subvolume snapshot -r @blank-tmp @blank

# Delete the temp subvolume
btrfs subvolume delete @blank-tmp
```

### [luna] 5. System Installation

Run the NixOS installation command. This configuration uses the luna host
defined in your flake.

```bash
sudo nixos-install --no-root-password --flake .#luna
```

> [!NOTE] If running that exact command. Make sure you are in the dir with the
> flake.nix

### [luna] 6. Finalize

Once the installation is complete, unmount your drives and reboot:

```bash
reboot
```

## kino

> [!NOTE] **`kino`** uses a single unencrypted Btrfs disk. (Home theater PC)
> Nobody has a password on it. It is managed as root over Tailscale SSH.

### [kino] 1. Partitioning with Disko

Set `device` in `disko/kino.nix` to the real drive, then:

```bash
sudo nix --extra-experimental-features "nix-command flakes" \
 run github:nix-community/disko -- \
 --mode disko ./disko/kino.nix
```

Compare the kernel modules in `modules/machines/kino.nix` with the output of
`nixos-generate-config --show-hardware-config --root /mnt`.

### [kino] 2. Btrfs Subvolume Setup

```bash
sudo mkdir /btrfs-tmp
sudo mount -o subvolid=5 /dev/disk/by-label/kino /btrfs-tmp
sudo btrfs subvolume create /btrfs-tmp/@blank-tmp
sudo btrfs subvolume snapshot -r /btrfs-tmp/@blank-tmp /btrfs-tmp/@blank
sudo btrfs subvolume delete /btrfs-tmp/@blank-tmp
sudo umount /btrfs-tmp
```

### [kino] 3. Tailscale Key

Without this there is no way to log in. Create a one-time auth key in the
Tailscale admin console and save it on the new disk. Never commit it.

```bash
sudo install -m 600 /dev/null /mnt/persist/tailscale-authkey
sudo nano /mnt/persist/tailscale-authkey
```

Use a network cable for the first boot. For Wi-Fi, first copy a NetworkManager
connection file to `/mnt/persist/etc/NetworkManager/system-connections/`, owned
by root with mode 600.

### [kino] 4. System Installation

```bash
sudo nixos-install --no-root-password --flake .#kino
reboot
```

### [kino] 5. Finalize

In the Tailscale admin console, turn off key expiry for `kino`, or it will lock
you out when the key expires. The tailnet's SSH rules must allow you to log in
as `root`.

Then install Plex from another machine. It shows up in the GNOME app list:

```bash
ssh root@kino
rm /persist/tailscale-authkey
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install flathub tv.plex.PlexDesktop
```

A keyboard and mouse are needed once, to sign in to Plex.

### [kino] Updating

```bash
nixos-rebuild switch --flake .#kino --target-host root@kino
```
