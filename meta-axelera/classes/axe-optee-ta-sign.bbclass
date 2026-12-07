# Builds, signs and installs OP-TEE TAs with the key OP-TEE accepts.
# u-boot-rockchip puts the public half of the same key into BL32 with
# change_puk.
#
# Recipes set TA_DEV_KIT_DIR and list their TA source directories in
# AXE_TA_DIRS.
# Recipes that build TAs their own way (e.g. optee-test-rockchip) leave
# AXE_TA_DIRS empty and must pass TA_SIGN_KEY=${AXE_TA_SIGN_KEY} themselves.

inherit python3native

DEPENDS += "python3-pycryptodomex-native"

# Directory with oem_privkey.pem.
# If empty, sign with Rockchip's public test key.
AXE_OPTEE_TA_SIGN_KEY_DIR ?= ""

AXE_TA_SIGN_KEY = "${@'${AXE_OPTEE_TA_SIGN_KEY_DIR}/oem_privkey.pem' if d.getVar('AXE_OPTEE_TA_SIGN_KEY_DIR') else '${TA_DEV_KIT_DIR}/keys/oem_privkey.pem'}"

AXE_TA_KEY_CHECKSUM = "${@'${AXE_OPTEE_TA_SIGN_KEY_DIR}/oem_privkey.pem:True' if d.getVar('AXE_OPTEE_TA_SIGN_KEY_DIR') else ''}"

# Set to "1" for TAs that must never be signed with Rockchip's public test key.
AXE_TA_REQUIRE_CUSTOM_KEY ?= "0"

python () {
    if bb.utils.to_boolean(d.getVar('AXE_TA_REQUIRE_CUSTOM_KEY')) and \
       not d.getVar('AXE_OPTEE_TA_SIGN_KEY_DIR'):
        raise bb.parse.SkipRecipe("AXE_OPTEE_TA_SIGN_KEY_DIR is not set: "
                                  "this TA must be signed with a custom key. "
                                  "See documentation.")
}

# TA source directories, relative to ${S}.
# Each must have a Makefile that includes the dev kit's ta_dev_kit.mk.
AXE_TA_DIRS ?= ""

do_compile_ta() {
	for dir in ${AXE_TA_DIRS}; do
		oe_runmake -C ${S}/$dir \
			CROSS_COMPILE=${HOST_PREFIX} \
			TA_DEV_KIT_DIR=${TA_DEV_KIT_DIR} \
			TA_SIGN_KEY=${AXE_TA_SIGN_KEY} \
			O=${B}/ta/$dir
	done
}
do_compile_ta[cleandirs] = "${B}/ta"
addtask compile_ta after do_configure before do_compile

# Re-sign when the key changes, whichever task signs
do_compile_ta[file-checksums] += "${AXE_TA_KEY_CHECKSUM}"
do_compile[file-checksums] += "${AXE_TA_KEY_CHECKSUM}"

do_install:append() {
	for dir in ${AXE_TA_DIRS}; do
		install -d ${D}${nonarch_base_libdir}/optee_armtz
		install -m 0444 ${B}/ta/$dir/*.ta ${D}${nonarch_base_libdir}/optee_armtz/
	done
}

FILES:${PN} += "${nonarch_base_libdir}/optee_armtz/"
