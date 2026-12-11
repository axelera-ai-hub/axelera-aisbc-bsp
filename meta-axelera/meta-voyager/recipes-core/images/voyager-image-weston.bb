# Build a simple, minimal root filesystem with wayland and weston.

SUMMARY = "Voyager image with Wayland and Weston"

require voyager-image.inc

EXTRA_USERS_PARAMS += " usermod -aG docker,axelera weston;"

IMAGE_FEATURES:append = " \
    hwcodecs \
    splash \
    weston \
    overlayfs-etc \
"

IMAGE_INSTALL:append = " \
    fontconfig \
    fontconfig-utils \
    foot \
    glslang \
    libdrm-tests \
    mender-axelera-state-scripts \
    mesa-demos \
    ta-security-rollback-checkpoint \
    ttf-noto-emoji-color \
    wayland \
    weston-xwayland \
    xhost \
    xwayland \
"

ENG_PACKAGES += "\
    alsa-utils \
"

# security tools
#IMAGE_INSTALL:append = " \
#    clamav \
#"

PACKAGE_EXCLUDE_COMPLEMENTARY += "protobuf"

SYSTEMD_DEFAULT_TARGET = "graphical.target"

do_image_wic[depends] += "virtual/kernel:do_deploy"
