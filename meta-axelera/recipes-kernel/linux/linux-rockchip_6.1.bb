# Copyright (C) 2024, Rockchip Electronics Co., Ltd
# Released under the MIT license (see COPYING.MIT for the terms)

require recipes-kernel/linux/cve-exclusion_6.1.inc
require recipes-kernel/linux/linux-yocto.inc
require linux-rockchip.inc

inherit local-git

LIC_FILES_CHKSUM = "file://COPYING;md5=6bc538ed5bd9a7fc9398086aedcd7e46"

SRC_URI += "\
    ${REMOTE_REPOS_PREFIX}linux-rockchip.git;protocol=${REMOTE_PROTOCOL};branch=rk3588-v6.1.148; \
    file://${THISDIR}/files/cgroups.cfg \
    file://${THISDIR}/files/axelera.cfg \
    file://${THISDIR}/files/security.cfg \
    file://${THISDIR}/linux-rockchip_6.1/0001-Revert-pinctrl-devicetree-do-not-goto-err-when-probi.patch \
"

SRC_URI:append:itx-3588j = " \
    file://${THISDIR}/files/firefly.cfg \
"

SRC_URI:append = " \
    ${@bb.utils.contains('IMAGE_FSTYPES', 'ext4', \
    'file://${THISDIR}/files/ext4.cfg', \
    '', \
    d)} \
"

SRC_URI:append = " ${@'' if d.getVar('AXE_ENGINEERING_BUILD') == '1' else 'file://${THISDIR}/files/production.cfg'}"

SRCREV = "1eb2394bc8ef2b7c89c56c875069f0248b87615e"

KERNEL_VERSION_SANITY_SKIP = "1"
LINUX_VERSION ?= "6.1.148"
