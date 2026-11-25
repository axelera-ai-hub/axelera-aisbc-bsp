FILESEXTRAPATHS:prepend := "${THISDIR}/initramfs-framework-dm:"

SRC_URI:append = " file://dmcrypt"

do_install:append() {
    install -m 0755 ${WORKDIR}/dmcrypt ${D}/init.d/81-dmcrypt
}

PACKAGES:append = " initramfs-module-dmcrypt"
SUMMARY:initramfs-module-dmcrypt = "initramfs support for the encrypted /data partition"
FILES:initramfs-module-dmcrypt = "/init.d/81-dmcrypt"

# The module is built on every build, even unencrypted ones.
# Since the axe-luks recipe is skipped when AXE_OPTEE_TA_SIGN_KEY_DIR
# is unset, we need to hide axe-luks from builds that do NOT have
# axe-data-crypt distro feature to avoid breaking them.
RDEPENDS:initramfs-module-dmcrypt = " \
    ${PN}-base \
    initramfs-module-udev \
    ${@bb.utils.contains('DISTRO_FEATURES', 'axe-data-crypt', 'axe-luks cryptsetup util-linux-sfdisk util-linux-partx', '', d)} \
"
