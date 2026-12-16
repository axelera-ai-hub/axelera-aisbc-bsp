inherit extrausers

# Force gid 1000 to ensure that the Ubuntu user in the docker container,
# and the axelera group on the host have the same GID. This allows permissions
# between the Ubuntu user in the docker container to be shared between the host
# and the container.
EXTRA_USERS_PARAMS = "\
  groupadd docker; \
  groupadd -g 1000 axelera; \
"

AXE_USER_PASSWORD ?= ""
AXE_ROOT_PASSWORD ?= ""

python () {
    for var in ('AXE_USER_PASSWORD', 'AXE_ROOT_PASSWORD'):
        if not d.getVar(var):
            bb.fatal("%s is empty: users would have no password" % var)
}

EXTRA_USERS_PARAMS += " useradd -m -p '${AXE_USER_PASSWORD}' -g axelera -G axelera,docker,video,input ${WESTON_USER}; "
EXTRA_USERS_PARAMS += " usermod -p '${AXE_ROOT_PASSWORD}' root; "

do_create_mount_points() {
    mkdir -p ${IMAGE_ROOTFS}/data
    mkdir -p ${IMAGE_ROOTFS}/factory
}

do_change_home_ownerships() {
    chown -R "${WESTON_USER}":axelera "${IMAGE_ROOTFS}/home/${WESTON_USER}"
    chmod 0775 "${IMAGE_ROOTFS}/home/${WESTON_USER}"
}

do_set_extra_path() {
    echo 'export PATH="$PATH:/usr/local/bin:/usr/sbin:/sbin"' >> "${IMAGE_ROOTFS}/etc/profile"
}

ROOTFS_POSTPROCESS_COMMAND:append = " do_change_home_ownerships; do_create_mount_points; do_set_extra_path;"
