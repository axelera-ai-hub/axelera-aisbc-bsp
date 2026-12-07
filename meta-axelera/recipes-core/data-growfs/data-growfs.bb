SUMMARY = "Grow the /data filesystem to fill its partition"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://data-growfs.service"

inherit allarch

do_install() {
    install -D -m 0644 ${WORKDIR}/data-growfs.service \
        ${D}${systemd_system_unitdir}/data-growfs.service

    install -d ${D}${systemd_system_unitdir}/data.mount.wants
    ln -s ../data-growfs.service \
        ${D}${systemd_system_unitdir}/data.mount.wants/data-growfs.service
}

FILES:${PN} = "${systemd_system_unitdir}"

RDEPENDS:${PN} = "systemd"
