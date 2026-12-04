SUMMARY = "SECURITY-ROLLBACK-CHECKPOINT TA and client"
DESCRIPTION = "OP-TEE TA that allows reading and writing on RPMB \
matching bootavb read_rollback and write_rollback."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit axe-optee-ta-sign deploy
require recipes-security/optee/optee.inc

DEPENDS += "optee-rockchip"

SRC_URI = " \
    ${REMOTE_REPOS_PREFIX}optee-rockchip;protocol=ssh;branch=master;destsuffix=optee-rockchip;name=optee \
    ${REMOTE_REPOS_PREFIX}ta-security-rollback-checkpoint.git;protocol=ssh;branch=master;name=ta \
"

SRCREV_optee = "bf8d67f6e8e8b269e0198b45353440ba78c2b881"
SRCREV_ta = "cde14ebf2ca23552136ff8d9f26d8a3e8f949550"
SRCREV_FORMAT = "optee_ta"

S = "${WORKDIR}/git"
B = "${WORKDIR}/build"

COMPATIBLE_MACHINE = "(antelao-3588|itx-3588j)"

TA_DEV_KIT_DIR = "${WORKDIR}/optee-rockchip/rk_tee_user/v2/export-ta_arm64"

# Must match BINARY in source project's ta/Makefile and SECURITY_ROLLBACK_CHECKPOINT_TA_UUID in
# include/security_rollback_checkpoint_ta.h
TA_UUID = "ed2982cd-480d-41eb-a6da-a1ed3a86246f"

AXE_TA_DIRS = "ta"

CFG_OPTEE_ALWAYS_USE_SECURITY_PARTITION = "${@'y' \
if bb.utils.to_boolean(d.getVar('AXE_OPTEE_ALWAYS_USE_SECURITY_PARTITION') or '0') else 'n'}"

EXTRA_OEMAKE += " \
    CFG_OPTEE_ALWAYS_USE_SECURITY_PARTITION=${CFG_OPTEE_ALWAYS_USE_SECURITY_PARTITION} \
"

do_compile[cleandirs] = "${B}/host"
do_compile() {
    ${CC} ${CFLAGS} ${LDFLAGS} -I${S}/include \
        ${S}/host/security_rollback_checkpoint_client.c -o ${B}/security-rollback-checkpoint -lteec
}

do_install() {
    install -D -m 0755 ${B}/security-rollback-checkpoint ${D}${bindir}/security-rollback-checkpoint
}

RDEPENDS:${PN} += "optee-rockchip"

PACKAGE_ARCH = "${MACHINE_ARCH}"
