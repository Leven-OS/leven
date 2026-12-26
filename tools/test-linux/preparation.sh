#!/bin/bash
# Prepares clean Ubuntu 26.04 in WSL; run as root, repeatable
set -e
export DEBIAN_FRONTEND=noninteractive
id leven >/dev/null 2>&1 || useradd -m -s /bin/bash -c Leven leven
printf '[boot]\nsystemd=true\n[user]\ndefault=leven\n[interop]\nappendWindowsPath=false\n[network]\nhostname=desktop-vyvoj\n' > /etc/wsl.conf
apt-get update -qq
apt-get install -y -qq --no-install-recommends plasma-desktop plasma-workspace kwin-wayland breeze dolphin konsole kde-spectacle \
  pipewire pipewire-pulse wireplumber xdg-desktop-portal-kde plasma-pa fonts-noto-core breeze-icon-theme kde-config-gtk-style qdbus-qt6 dbus-x11 mesa-utils language-pack-cs \
  qml6-module-org-kde-kirigami cmake extra-cmake-modules g++ qt6-base-dev qt6-declarative-dev libplasma-dev kwin-dev \
  ninja-build qt6-tools-dev qt6-l10n-tools qt6-svg-dev liblayershellqtinterface-dev libkf6{windowsystem,service,kio,config,i18n,iconthemes,coreaddons,globalaccel,guiaddons}-dev baloo6 \
  plasma-workspace-dev plasma-wayland-protocols papirus-icon-theme python3-fonttools python3-brotli kcalc gwenview okular elisa kate ark kolourpaint \
  cargo rustc clang libmpv-dev libpoppler-qt6-dev poppler-utils ffmpeg libkf6calendarcore-dev </dev/null
apt-get install -y -qq --no-install-recommends $(cat "$(dirname "$0")/packages.txt") </dev/null
usermod -aG video,render leven
# KWin needs a graphics device, WSL has none in /dev/dri
cat > /etc/systemd/system/leven-graphics.service <<'U'
[Unit]
Description=Virtual graphics device for KWin
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/sbin/modprobe vgem
ExecStart=/bin/sh -c 'sleep 1; chgrp render /dev/dri/renderD* && chmod 660 /dev/dri/renderD*; chgrp video /dev/dri/card* && chmod 660 /dev/dri/card*'
[Install]
WantedBy=multi-user.target
U
systemctl daemon-reload
systemctl enable --now leven-graphics.service
echo DONE
