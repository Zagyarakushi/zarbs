#!/bin/sh

# THIS SCRIPT WILL WIPE ALL DATA!
# Make sure to look through every lines and commands before using!

# The default is for PC with 2 drives. Such as a HDD and SSD. If you have different setup then modify accordingly.

# Change these!
KEYMAP="" # "us", "uk" etc.
BOOTPARTITION="" # Your partition. For example "/dev/sda1".
ROOTPARTITION="" # Your partiion. For example "/dev/sda2".
HOMEPARTITION="" # Your partition. For example "/dev/sda3".

loadkeys $KEYMAP

cryptsetup -y -y -c aes-xts-plain64 -s 512 -h sha512 --use-random luksFormat $ROOTPARTITION # Encrypt with password (For first drive.).

dd if=/dev/urandom of=key bs=1024 count=20 # For keyfile (Remove if not using second drive).

cryptsetup -y -y -c aes-xts-plain64 -s 512 -h sha512 --use-random --key-file key luksFormat $HOMEPARTITION # Encrypt with keyfile (For second drive. Remove if not using second drive.).

cryptsetup luksOpen $ROOTPARTITION root # Open encrypted root.

cryptsetup --key-file key luksOpen $HOMEPARTITION home # For second drive. Remove if not needed.

# Create lvm
pvcreate /dev/mapper/home # Create physical volume on second drive. Change to first drive if needed. For example /dev/mapper/root.
vgcreate lvmpool /dev/mapper/home # Create volume group. The format is name of group then the physical volume.
lvcreate -L 16G -n swap lvmpool # For logical volume swap.
lvcreate -l 100%FREE -n home lvmpool # For logical volume home.

# NOTE
# create logical volume root if you are only using one drive. You should do more research if any of these doesn't make sense.

# Format partitions
mkfs.fat -F32 $BOOTPARTITION # Boot
mkswap /dev/mapper/lvmpool-swap # Swap
swapon /dev/mapper/lvmpool-swap # Mount swap
mkfs.ext4 /dev/mapper/root # Root
mkfs.ext4 /dev/mapper/lvmpool-home # Home

# Mount partition
mount /dev/mapper/root /mnt
mkdir /mnt/boot
mkdir /mnt/home
mount $BOOTPARTITION /mnt/boot
mount /dev/mapper/lvmpool-home /mnt/home

xbps-install -S -y --repository=https://alpha.de.repo.voidlinux.org/current/musl -r /mnt base-minimal lvm2 cryptsetup grub-x86_64-efi neovim NetworkManager elogind eudev e2fsprogs usbutils pciutils mdocml linux kbd iputils iproute2 ncurses bash fish-shell dbus-elogind dbus-elogind-libs dbus-elogind-x11 polkit git opendoas # I use base-minimal and add required packages myself. You may or may not need these packages. Note that sudo is not included.

sed -i 's/022/077/g' /mnt/etc/profile # Change umask for better security. I never had any problems with this but if you have any permission related problem then this might be it.

mkdir /mnt/var/local # For storing keyfile. If there are better directory, please tell me.
cp key /mnt/var/local/ # Copy keyfile.

echo "home UUID=$(blkid -s UUID -o value $HOMEPARTITION) /var/local/key" > /mnt/etc/crypttab # Add an entry to crypttab to enable automatic decryption of second drive.

for dir in dev proc sys run; do mkdir -p /mnt/$dir ; mount --rbind /$dir /mnt/$dir ; mount --make-rslave /mnt/$dir ; done # Mount stuff to /mnt. Copy pasted from void linux website. If there are better ways please tell me.

cp voidsetup.sh /mnt/ # Copy the next script thats needed.

chroot /mnt /bin/bash
