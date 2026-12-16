IMAGE_FEATURES:append = " ssh-server-openssh read-only-rootfs"

BUILD_VARIANT = "${@'eng-' if d.getVar('AXE_ENGINEERING_BUILD') == '1' else ''}"

IMAGE_LINK_NAME = "${IMAGE_BASENAME}-${BUILD_VARIANT}${MACHINE}-${DISTRO_VERSION}"

ENG_PACKAGES = " \
    android-tools-adbd \
    android-tools-conf-rockchip \
    clinfo \
    cryptsetup \
    fio \
    htop \
    iperf3 \
    librkcrypto-test \
    lmsensors \
    minicom \
    optee-test-rockchip \
    packagegroup-core-selinux \
    testusb \
    strace \
    stress-ng \
    u3loop \
    voyager-sdk \
    vulkan-tools \
    kernel-module-usbtest \
"

IMAGE_INSTALL = " \
    auditd \
    avahi-daemon \
    avahi-autoipd \
    avahi-utils \
    axelera-container \
    curl \
    data-growfs \
    docker \
    e2fsprogs-mke2fs \
    e2fsprogs-resize2fs \
    ffmpeg-rockchip \
    gstreamer1.0-libav \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-ugly \
    gstreamer1.0-rockchip \
    kernel-module-axelera \
    kernel-module-g-zero \
    kernel-module-usb-f-ss-lb \
    libdrm \
    libselinux-bin \
    libubootenv \
    libzip \
    mender-commit-check \
    mender-files-setup \
    mender-voyager-update-module \
    networkmanager \
    networkmanager-nmcli \
    opencv \
    optee-rockchip \
    os-release \
    packagegroup-core-boot \
    pciutils \
    policycoreutils-loadpolicy \
    policycoreutils-sestatus \
    policycoreutils-setfiles \
    python3 \
    python3-pip \
    refpolicy \
    rockchip-libmali \
    u-boot-fw-utils \
    udev-conf-axelera \
    usbutils \
    wireguard-tools \
    xauth \
"

IMAGE_INSTALL:append:itx-3588j = " \
    bash \
    firefly-fan \
    rockchip-npu-firefly \
"

IMAGE_INSTALL:append = "${@' ' + (d.getVar('ENG_PACKAGES') or '') if d.getVar('AXE_ENGINEERING_BUILD') == '1' else ''}"

# package-management installs ROOTFS_PKGMANAGE ("dpkg apt").
# apt doesn't work anyways and pulls in bash (GPLv3).
# keep dpkg only, as we need it for kernel driver upgrades.
FEATURE_PACKAGES_package-management:remove = "apt"

PREFERRED_VERSION:strace = "6.9"

IMAGE_LINGUAS = "c"

IMAGE_INIT_MANAGER  = "systemd"

# Block both GPLv3 and LGPLv3 (both "only" and "or-later" variants)
AXE_INCOMPATIBLE_LICENSE = " \
    GPL-3.0-only \
    GPL-3.0-or-later \
    LGPL-3.0-only \
    LGPL-3.0-or-later \
    AGPL-3.0-only \
    AGPL-3.0-or-later \
"

INCOMPATIBLE_LICENSE = "${@oe.utils.conditional('AXE_ENGINEERING_BUILD', '1', '', '${AXE_INCOMPATIBLE_LICENSE}', d)}"

inherit voyager-image
