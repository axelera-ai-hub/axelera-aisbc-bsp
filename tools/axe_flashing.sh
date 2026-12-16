#!/bin/bash
# Reboot or flash an Embedded 111c board.
#
#   axe_flashing.sh reboot           reboot the board
#   axe_flashing.sh flash <image>    flash, depending on the image type:
#       *.mender                     adb push to /data, mender-update install, reboot
#       *.wic[.gz|.bz2|.xz|.zst]     write the whole eMMC from MaskROM, then reset
#       *.update.img                 Rockchip update image (upgrade_tool UF)
#
# Environment:
#   LOADER   loader binary   (default: rk3588_spl_loader_*.bin next to this script)
#   ADB      adb command     (default: adb, e.g. ADB="adb -s 3a6219273486f37b")
#
# Requires adb on the host, for .mender images and to reboot the board into
# the bootloader. Production images have no adbd, so the board must be put
# in MaskROM mode by hand and .mender images must be flashed manually.
# Please install it on your machine before using.
# On Debian-based distros:
#   apt install adb

set -eu

TOOLS_DIR=$(cd "$(dirname "$0")" && pwd)
UPGRADE_TOOL="$TOOLS_DIR/upgrade_tool"
ADB=${ADB:-adb}

die() { echo "error: $*" >&2; exit 1; }

usage() {
	sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
	exit 1
}

find_loader() {
	if [ -n "${LOADER:-}" ]; then
		echo "$LOADER"
		return
	fi
	set -- "$TOOLS_DIR"/rk3588_spl_loader_*.bin
	[ -e "$1" ] || die "no loader found in $TOOLS_DIR, set LOADER"
	[ $# -eq 1 ] || die "several loaders in $TOOLS_DIR, set LOADER"
	echo "$1"
}

upgrade_tool() {
	sudo "$UPGRADE_TOOL" "$@"
}

# Fail early if no Rockusb device (MaskROM or Loader mode) is connected.
require_device() {
	local out i
	out=$(upgrade_tool LD 2>&1) || true
	if printf '%s\n' "$out" | grep -q 'DevNo='; then
		return 0
	fi

	if [ "$($ADB get-state 2>/dev/null)" = "device" ]; then
		echo ">> Rebooting the board into the bootloader over adb"
		$ADB reboot bootloader || true
		for i in $(seq 30); do
			sleep 1
			out=$(upgrade_tool LD 2>&1) || true
			if printf '%s\n' "$out" | grep -q 'DevNo='; then
				return 0
			fi
		done
	fi

	printf '%s\n' "$out" >&2
	die "no Rockusb device connected: power or connect the board in MaskROM mode"
}

# Fail early if adb can't reach exactly one board (honours ADB="adb -s ...").
require_adb() {
	local state
	state=$($ADB get-state 2>&1) || true
	if [ "$state" != "device" ]; then
		$ADB devices >&2 || true
		die "no adb device ready ($state): check the cable, or set ADB=\"adb -s <serial>\" with several boards"
	fi
}

download_loader() {
	local loader
	require_device
	loader=$(find_loader)
	[ -f "$loader" ] || die "loader not found: $loader"
	echo ">> Downloading loader $(basename "$loader")"
	upgrade_tool DB "$loader"
}

cmd_reboot() {
	download_loader
	echo ">> Resetting the board"
	upgrade_tool RD
}

flash_mender() {
	local image=$1 remote
	remote="/data/$(basename "$image")"
	require_adb
	echo ">> Pushing $(basename "$image") to the board"
	$ADB push "$image" "$remote"
	echo ">> Installing with mender-update"
	$ADB shell "mender-update install '$remote'"
	$ADB shell "rm -f '$remote'"
	echo ">> Rebooting"
	# adb loses the connection while the board reboots, so ignore its exit code.
	$ADB shell reboot || true
}

flash_wic() {
	local image=$1
	case "$image" in
	*.wic) ;;
	*.wic.gz|*.wic.bz2|*.wic.xz|*.wic.zst)
		WIC_TMP=$(mktemp --suffix=.wic)
		trap 'rm -f "$WIC_TMP"' EXIT
		echo ">> Decompressing $(basename "$image")"
		case "$image" in
		*.gz)  gzip  -dc "$image" > "$WIC_TMP" ;;
		*.bz2) bzip2 -dc "$image" > "$WIC_TMP" ;;
		*.xz)  xz    -dc "$image" > "$WIC_TMP" ;;
		*.zst) zstd  -dc "$image" > "$WIC_TMP" ;;
		esac
		image=$WIC_TMP
		;;
	esac

	download_loader
	echo ">> Writing $(basename "$1") to the eMMC"
	upgrade_tool WL 0 "$image"
	echo ">> Resetting the board"
	upgrade_tool RD
}

flash_update_img() {
	require_device
	echo ">> Flashing $(basename "$1")"
	upgrade_tool UF "$1"
}

cmd_flash() {
	local image=${1:-}
	[ -n "$image" ] || usage
	[ -f "$image" ] || die "image not found: $image"

	case "$image" in
	*.mender)                                    flash_mender "$image" ;;
	*.wic|*.wic.gz|*.wic.bz2|*.wic.xz|*.wic.zst) flash_wic "$image" ;;
	*.update.img)                                flash_update_img "$image" ;;
	*) die "unknown image type: $image (expected .mender, .wic[.gz|.bz2|.xz|.zst] or .update.img)" ;;
	esac
}

[ -x "$UPGRADE_TOOL" ] || die "upgrade_tool not found or not executable: $UPGRADE_TOOL"

case "${1:-}" in
reboot) cmd_reboot ;;
flash)  shift; cmd_flash "$@" ;;
*)      usage ;;
esac
