FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SCRIPT_NAME = "ArtifactCommit_Leave_50_rollback_index"
SHA_FILE = "${SCRIPT_NAME}.sha256"

SRC_URI = "file://${SCRIPT_NAME}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = " \
    file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10 \
"

inherit mender-state-scripts

FILES:${PN} += "${datadir}/mender/${SHA_FILE}"

do_compile() {
    cp ${WORKDIR}/${SCRIPT_NAME} ${MENDER_STATE_SCRIPTS_DIR}/${SCRIPT_NAME}
    sha256sum < ${WORKDIR}/${SCRIPT_NAME} > ${B}/${SHA_FILE}
}

do_install() {
    install -D -m 0644 ${B}/${SHA_FILE} ${D}${datadir}/mender/${SHA_FILE}
}
