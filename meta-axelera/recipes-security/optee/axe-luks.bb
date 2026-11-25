SUMMARY = "AXELERA LUKS TA and client"
DESCRIPTION = "OP-TEE TA that derives the /data LUKS credential from the \
hardware unique key, and its client. Meant for the initramfs."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit axe-optee-ta-sign
require recipes-security/optee/optee.inc

DEPENDS += "optee-rockchip"

SRC_URI = " \
    ${REMOTE_REPOS_PREFIX}optee-rockchip;protocol=ssh;branch=master;destsuffix=optee-rockchip \
    file://include/axe_luks_ta.h \
    file://ta/Makefile \
    file://ta/sub.mk \
    file://ta/axe_luks_ta.c \
    file://ta/user_ta_header_defines.h \
    file://host/axe_luks_client.c \
"
SRCREV = "bf8d67f6e8e8b269e0198b45353440ba78c2b881"

S = "${WORKDIR}"
B = "${WORKDIR}/build"

COMPATIBLE_MACHINE = "(antelao-3588|itx-3588j)"

TA_DEV_KIT_DIR = "${WORKDIR}/optee-rockchip/rk_tee_user/v2/export-ta_arm64"

# For security reasons, we cannot allow data encryption
# using the public Rockchip test keys
AXE_TA_REQUIRE_CUSTOM_KEY = "1"
AXE_TA_DIRS = "ta"

do_compile[cleandirs] = "${B}/host"
do_compile() {
    ${CC} ${CFLAGS} ${LDFLAGS} -I${S}/include \
        ${S}/host/axe_luks_client.c -o ${B}/host/axe-luks-client -lteec
}

do_install() {
    install -D -m 0755 ${B}/host/axe-luks-client ${D}${bindir}/axe-luks-client
}

RDEPENDS:${PN} += "optee-rockchip"

PACKAGE_ARCH = "${MACHINE_ARCH}"
