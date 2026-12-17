FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://axelera.cfg"

# meta-selinux replaces each applet link with a "#!/usr/bin/busybox.nosuid"
# script, so that each one has its own file and label.
# For sh this breaks login shells.
# Make the sh wrapper a copy of the binary instead.
busybox_sh_binary () {
    find ${PKGD}${libdir}/busybox -name sh -type f | while read -r w; do
        cp -L --remove-destination ${PKGD}${base_bindir}/busybox.nosuid "$w"
        chmod 0755 "$w"
    done
}
PACKAGE_PREPROCESS_FUNCS:append = " ${@bb.utils.contains('DISTRO_FEATURES', 'selinux', 'busybox_sh_binary', '', d)}"
