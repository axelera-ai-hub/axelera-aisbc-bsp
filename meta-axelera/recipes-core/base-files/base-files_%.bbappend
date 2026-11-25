FILESEXTRAPATHS:prepend:axelera-machine := "${THISDIR}/files:"

SRC_URI:append:axelera-machine = " \
    file://fstab \
"

# With /data encrypted, the initramfs opens it as /dev/mapper/data
do_install:append:axelera-machine() {
    if ${@bb.utils.contains('DISTRO_FEATURES', 'axe-data-crypt', 'true', 'false', d)}; then
        sed -i 's|^/dev/mmcblk0p13\([[:space:]]\)|/dev/mapper/data\1|' ${D}${sysconfdir}/fstab
    fi
}
