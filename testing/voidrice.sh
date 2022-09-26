#!/bin/sh

# Add your username here.
USER=""

# Install programs
# These are what I use and you probably want to change this one massive line of list of programs.
xbps-install -S -y void-repo-nonfree

# Media
xbps-install -S -y pipewire libspa-bluetooth mpv yt-dlp ffmpeg pipe-viewer pulsemixer ncmpcpp mpd cmus mpc newsboat sxiv

# Graphics driver
xbps-install -S -y mesa mesa-dri vulkan-loader mesa-vaapi mesa-vdpa vdpauinfo libva-utils libva-vdpau-driver xf86-video-amdgpu mesa-vulkan-radeon intel-video-accel mesa-vulkan-intel xf86-video-intel

# Brwosers
xbps-install -S -y firefox chromium netsurf w3m lynx torbrowser-launcher

# Android stuff
xbps-install -S -y android-tools simple-mtpfs android-udev-rules

# Printer
xbps-install -S -y cups cups-filters sane gutenprint

# Input method
xbps-install -S -y fcitx fcitx-mozc fcitx-configtool libfcitx-gtk3 libfcitx-gtk libfcitx

# Hostname resolution
xbps-install -S -y avahi avahi-utils nss-mdns nsss mDNSResponder

# Bluetooth
xbps-install -S -y bluez

# To compile suckless tool
xbps-install -S -y  pkg-config libX11-devel libXft-devel libXinerama-devel libXrandr-devel make tcc gcc libgcc-devel musl musl-devel glib glib-devel

# Fonts
xbps-install -S -y noto-fonts-cjk noto-fonts-emoji noto-fonts-ttf noto-fonts-ttf-extra font-awesome

# Office
xbps-install -S -y libreoffice texlive-bin

# Image editors
xbps-install -S -y gimp inkskape krita

# Virtual machine
xbps-install -S -y virt-manager virt-manager-tools libvirt qemu

# xorg
xbps-install -S -y xorg-minimal

# Text editor
xbps-install -S -y emacs-gtk3 neovim sam

# Password managers
xbps-install -S -y keepassxc pass

# Misc
xbps-install -S -y htop calcurse wget curl cmatrix neofetch dunst dosfstools libnotify exfat-utils ntfs-3g maim xclip socklog-void ntp  snooze xset xsetroot man-db setxkbmap xdg-user-dirs xrandr xss-lock unzip unrar intel-ucode ufw arandr xdpyinfo redshift man-pages man-pages-posix xdotool xrdb tmux xwallpaper unclutter-xfixes atool picom aria2 python3-pip libinput less openssh flatpak xdg-user-dirs-gtk xdg-desktop-portal xdg-desktop-portal-gtk python3-distro python3-magic libcaca python3-dbus libinput-gestures tlp-rdw smartmontools acpilight

# Flatpak
flatpak --user remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Flatpak apps
flatpak --user install flathub com.microsoft.Teams
flatpak --user install flathub org.kde.kdenlive
flatpak --user install flathub com.valvesoftware.Steam
flatpak --user install flathub com.bitwarden.desktop
flatpak --user install flathub com.github.micahflee.torbrowser-launcher


# Remove unnecesarry ttys.
rm /var/service/agetty-tty6
rm /var/service/agetty-tty5
rm /var/service/agetty-tty4
rm /var/service/agetty-tty3

# Make sure ttys are not started.
touch /etc/sv/agetty-tty6/down
touch /etc/sv/agetty-tty5/down
touch /etc/sv/agetty-tty4/down
touch /etc/sv/agetty-tty3/down

# Configure ufw and enable it
xbps-reconfigure ufw
ufw enable

# Add services to startup
ln -s /etc/sv/ufw /var/service/
ln -s /etc/sv/socklog-unix /var/service/
ln -s /etc/sv/nanoklogd /var/service/
ln -s /etc/sv/avahi-daemon /var/service/
ln -s /etc/sv/cupsd /var/service/
ln -s /etc/sv/isc-ntpd /var/service/
ln -s /etc/sv/libvirtd /var/service/
ln -s /etc/sv/virtlockd /var/service/
ln -s /etc/sv/virtlogd /var/service/
ln -s /etc/sv/bluetoothd /var/service/
ln -s /etc/sv/tlp /var/service/

# Add user to groups
gpasswd -a "$USER" libvirt
gpasswd -a "$USER" bluetooth
gpasswd -a "$USER" kvm

# Configure avahi stuff
echo "passwd:         files" > /etc/nsswitch.conf
echo "group:          files" >> /etc/nsswitch.conf
echo "shadow:         files" >> /etc/nsswitch.conf
echo "hosts:          files mdns mdns4_minimal mdns4 myhostname mdns_minimal [NOTFOUND=return] dns" >> /etc/nsswitch.conf
echo "networks:       files" >> /etc/nsswitch.conf
echo "protocols:      files" >> /etc/nsswitch.conf
echo "services:       files" >> /etc/nsswitch.conf
echo "ethers:         files" >> /etc/nsswitch.conf
echo "rpc:            files" >> /etc/nsswitch.conf

# Configure suspend
echo "#!/bin/sh" > /etc/zzz.d/suspend/lockbefore
echo "xset s activate" >> /etc/zzz.d/suspend/lockbefore
echo "sleep 1" >> /etc/zzz.d/suspend/lockbefore
chmod +x /etc/zzz.d/suspend/lockbefore

# Rootless xorg (Better security)
sed -i 's/yes/no/g' /etc/X11/Xwrapper.config

# Lockdown boot partition for security
chmod 700 /boot

# Lock root account
doas passwd --lock root

# Create directories and files so that they do not get created in $HOME
mkdir -p .config/mpd/playlists .local/bin .local/share/bash .local/share/calcurse/notes .local/share/gnupg .local/share/newsboat .local/share/pass .local/share/python .config/git .local/share/games

touch .local/share/python/python_history
touch .config/git/config
touch .config/git/credentials

# Install dwm, st dmenu, dwmblocks, slock and copy dotfiles to the appropriate directories.
# Create directory for all these stuffs.
mkdir -p /home/$USER/.local/share/gitstuff
cd /home/$USER/.local/share/gitstuff # Change directory to new directory.

# Clone and install my dwm configuration.
git clone https://gitlab.com/zagyarakushi/mydwm
cd mydwm
make
doas make install
cd /home/$USER/.local/share/gitstuff

# Clone and install my st configuration.
git clone https://gitlab.com/zagyarakushi/myst
cd myst
make
doas make install
cd /home/$USER/.local/share/gitstuff

# Clone and install my dmenu configuraiton.
git clone https://gitlab.com/zagyarakushi/mydmenu
cd mydmenu
make
doas make install
cd /home/$USER/.local/share/gitstuff

# Clone and install my dwmblocks configuration.
git clone https://gitlab.com/zagyarakushi/mydwmblocks
cd mydwmblocks
make
doas make install
cd /home/$USER/.local/share/gitstuff

# Clone and install my slock configuration.
git clone https://gitlab.com/zagyarakushi/myslock
cd myslock
make
doas make install
cd /home/$USER/.local/share/gitstuff

# Clone and setup my dotfiles.
git clone https://gitlab.com/zagyarakushi/myrice
cd myrice
#cp -r .bashrc .profile .config .local .themes .icons /home/$USER/

ln -sv .bashrc ~/.bashrc
ln -sv .profile ~/.profile
ln -sv .config ~/.config
ln -sv .local ~/.local
ln -sv .themes ~/.themes
ln -sv .icons ~/.icons
