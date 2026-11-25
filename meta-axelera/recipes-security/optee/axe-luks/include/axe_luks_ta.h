/* SPDX-License-Identifier: MIT */
/*
 * Interface shared between the AXELERA LUKS TA and its client.
 */
#ifndef AXE_LUKS_TA_H
#define AXE_LUKS_TA_H

/*
 * The System PTA includes the calling TA's UUID in the derivation input:
 * changing this UUID changes every device's derived secret, so it must stay
 * fixed for the life of the product. It can be shared by all devices, since
 * the HUK already makes each device's secret unique.
 */
#define TA_AXE_LUKS_UUID \
	{ 0x9bd53899, 0xa598, 0x4be0, \
	  { 0x83, 0x48, 0x13, 0x5e, 0xce, 0x5a, 0xc5, 0x9e } }

/*
 * Derive the secret for one volume.
 *
 * [in]  memref[0]  Context identifying the volume, 1 to
 *                  AXE_LUKS_CONTEXT_MAX_SIZE bytes.
 * [out] memref[1]  Exactly AXE_LUKS_SECRET_SIZE bytes.
 *
 * Returns TEE_ERROR_ACCESS_DENIED once the lock command has been issued.
 */
#define TA_AXE_LUKS_CMD_DERIVE_SECRET	0

/*
 * Refuse further derivations for the lifetime of this TA instance, that is
 * until the next reboot. There is no command that clears the lock.
 */
#define TA_AXE_LUKS_CMD_LOCK		1

/* The System PTA derives at most 32 bytes. */
#define AXE_LUKS_SECRET_SIZE		32

/* The System PTA accepts at most 1024 bytes of context. */
#define AXE_LUKS_CONTEXT_MAX_SIZE	1024

#endif /* AXE_LUKS_TA_H */
