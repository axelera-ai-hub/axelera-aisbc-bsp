/* SPDX-License-Identifier: MIT */
#ifndef USER_TA_HEADER_DEFINES_H
#define USER_TA_HEADER_DEFINES_H

#include "axe_luks_ta.h"

#define TA_UUID		TA_AXE_LUKS_UUID

/*
 * Share one instance across sessions and keep it loaded after they close,
 * so that the derivation lock lasts until the next reboot.
 *
 * OP-TEE 3.13 has no TA_FLAG_INSTANCE_KEEP_CRASHED, which would also keep
 * a crashed instance from being reloaded with the lock cleared.
 */
#define TA_FLAGS	(TA_FLAG_SINGLE_INSTANCE | \
			 TA_FLAG_INSTANCE_KEEP_ALIVE)

#define TA_STACK_SIZE	(2 * 1024)
#define TA_DATA_SIZE	(8 * 1024)

#define TA_DESCRIPTION	"AXELERA LUKS TA"

#endif /* USER_TA_HEADER_DEFINES_H */
