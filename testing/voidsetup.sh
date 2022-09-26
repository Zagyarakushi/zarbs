#!/bin/sh

# Change these!
SETHOSTNAME="" # Your host name
SETUSER="" # Your user name
SETKEYMAP="" # Same as the previous script. "us", "uk" etc.
SETTIMEZONE="" # For example, Europe/London

# These should be fine as long as the names of volume and volume group are the same.
# The boot partiion and root partition should be the physical partition as shown.
# If you only have one drive and have root in volume group then change root partition to be the logical volume.
HOMEPARTITION="/dev/mapper/lvmpool-home"
ROOTPARTITION="/dev/mapper/root"
BOOTPARTITION="/dev/sda1"
SWAPPARTITION="/dev/mapper/lvmpool-swap"
ROOTPARTITIONORG="/dev/sda2"

passwd root # Set root password

chown root:root / # Set owner
chmod 755 / # Set permission

echo LANG=en_US.UTF-8 > /etc/locale.conf # Set locale. Add country code after en_. For example en_GB or en_US.

export LANG=en_US.UTF-8 # Should be same as above.

# Set various settings
echo "HOSTNAME='$SETHOSTNAME'" > /etc/rc.conf
echo "HARDWARECLOCK='UTC'" >> /etc/rc.conf
echo "TIMEZONE='$SETTIMEZONE'" >> /etc/rc.conf
echo "KEYMAP='$SETKEYMAP'" >> /etc/rc.conf
echo "TTYS=2" >> /etc/rc.conf

echo "en_US.UTF-8 UTF-8" >> /etc/default/libc-locales # Again. Change after en_ to country code in caps.

ln -s /usr/share/zoneinfo/$SETTIMEZONE > /etc/localtime

hwclock --systohc --utc # Sync hardware/bios clock

echo $SETHOSTNAME > /etc/hostname

useradd -m -s /bin/oksh -U -G wheel,users,audio,video,input $SETUSER # Add user
passwd $SETUSER # Set password for user

xbps-reconfigure -f glibc-locales # Reconfigure locale

# Partition stuff
echo "UUID=$(blkid -s UUID -o value $HOMEPARTITION) /home   ext4    defaults                0       0" > /etc/fstab
echo "UUID=$(blkid -s UUID -o value $ROOTPARTITION) /   ext4    defaults                    0       0" >> /etc/fstab
echo "UUID=$(blkid -s UUID -o value $SWAPPARTITION) none   swap    defaults                    0       0" >> /etc/fstab
echo "UUID=$(blkid -s UUID -o value $BOOTPARTITION) /boot   vfat    defaults                    0       0" >> /etc/fstab

echo 'install_items+=" /var/local/key /etc/crypttab "' > /etc/dracut.conf.d/10-crypt.conf # For automatic decryption

echo 'hostonly=yes' > /etc/dracut.conf.d/hostonly.conf # To only enable features for this PC (Less bloat).

echo "GRUB_ENABLE_CRYPTODISK=y" >> /etc/default/grub # Allow encrypted drives

echo "rd.auto=1 cryptdevice=UUID= quiet" >> /etc/default/grub # This will be used to specify where to boot from and other parameters.

echo "UUID=$(blkid -s UUID -o value $ROOTPARTITIONORG)" >> /etc/default/grub # This is for UUID of root partition.

vim /etc/default/grub # Edit grub manually. 

# Install and configure grub
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id="Void Linux" --recheck
grub-mkconfig -o /boot/grub/grub.cfg

# Create the directory that windows uses and copy the efi file to the new directory because some
# bios are so buggy that they only boot from this directory like my PC.
mkdir /boot/EFI/BOOT
cp "/boot/EFI/Void Linux/grubx64.efi" /boot/EFI/BOOT/bootx64.efi
rm -rf "/boot/EFI/Void Linux" # Remove the directory grub created.

# Add some services to start at boot.
ln -s /etc/sv/NetworkManager /var/service/
ln -s /etc/sv/dbus /var/service/
ln -s /etc/sv/polkitd /var/service/
ln -s /etc/sv/elogind /var/service/

# Configure doas
echo "permit persist keepenv :wheel" > /etc/doas.conf # If the user is in wheel group then allow root privilege
echo "permit nopass keepenv root" >> /etc/doas.conf # If root then don't ask for password.
echo "permit nopass keepenv :wheel cmd reboot" >> /etc/doas.conf # Don't ask for password for this command.
echo "permit nopass keepenv :wheel cmd poweroff" >> /etc/doas.conf # Don't ask for password for this command.
echo "permit nopass keepenv :wheel cmd zzz" >> /etc/doas.conf # Don't ask for password for this command.
echo "permit nopass keepenv :wheel cmd ZZZ" >> /etc/doas.conf # Don't ask for password for this command.

gpasswd -a "$SETUSER" network # Add user to network group

xbps-reconfigure -fa
