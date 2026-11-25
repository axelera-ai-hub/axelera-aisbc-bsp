// SPDX-License-Identifier: MIT
/*
 * AXELERA LUKS TA.
 *
 * Derives the secret through OP-TEE's System PTA.
 *
 * OP-TEE 3.13 has no TA_FLAG_INSTANCE_KEEP_CRASHED: if this TA crashed after
 * the lock, a new instance could be loaded with the lock cleared. Every path
 * in this file therefore returns an error instead of panicking: inputs are
 * validated before use, no memory is allocated, and no API is called in a
 * way that panics on misuse.
 */
#include <inttypes.h>
#include <pta_system.h>
#include <stdbool.h>
#include <stdint.h>
#include <tee_internal_api.h>

#include "axe_luks_ta.h"

static const TEE_UUID system_uuid = PTA_SYSTEM_UUID;

/* TA_FLAGS in user_ta_header_defines.h keep this flag across sessions. */
static bool derivation_locked;

static TEE_Result derive_secret(uint32_t param_types,
				TEE_Param params[TEE_NUM_PARAMS])
{
	const uint32_t exp_param_types =
		TEE_PARAM_TYPES(TEE_PARAM_TYPE_MEMREF_INPUT,
				TEE_PARAM_TYPE_MEMREF_OUTPUT,
				TEE_PARAM_TYPE_NONE,
				TEE_PARAM_TYPE_NONE);
	TEE_TASessionHandle session = TEE_HANDLE_NULL;
	TEE_Param pta_params[TEE_NUM_PARAMS] = { };
	uint8_t secret[AXE_LUKS_SECRET_SIZE] = { };
	TEE_Result res = TEE_ERROR_GENERIC;
	uint32_t ret_origin = 0;

	if (derivation_locked) {
		EMSG("Derivation is locked");
		return TEE_ERROR_ACCESS_DENIED;
	}

	if (param_types != exp_param_types)
		return TEE_ERROR_BAD_PARAMETERS;

	if (!params[0].memref.buffer || params[0].memref.size == 0 ||
	    params[0].memref.size > AXE_LUKS_CONTEXT_MAX_SIZE)
		return TEE_ERROR_BAD_PARAMETERS;

	if (!params[1].memref.buffer ||
	    params[1].memref.size != sizeof(secret))
		return TEE_ERROR_BAD_PARAMETERS;

	res = TEE_OpenTASession(&system_uuid, TEE_TIMEOUT_INFINITE, 0, NULL,
				&session, &ret_origin);
	if (res != TEE_SUCCESS) {
		EMSG("Cannot open a session to the System PTA: %#" PRIx32, res);
		return res;
	}

	/* The System PTA requires its output buffer in secure memory */
	pta_params[0].memref.buffer = params[0].memref.buffer;
	pta_params[0].memref.size = params[0].memref.size;
	pta_params[1].memref.buffer = secret;
	pta_params[1].memref.size = sizeof(secret);

	res = TEE_InvokeTACommand(session, TEE_TIMEOUT_INFINITE,
				  PTA_SYSTEM_DERIVE_TA_UNIQUE_KEY,
				  exp_param_types, pta_params, &ret_origin);

	TEE_CloseTASession(session);

	if (res != TEE_SUCCESS) {
		EMSG("PTA_SYSTEM_DERIVE_TA_UNIQUE_KEY failed: %#" PRIx32, res);
		goto out;
	}

	TEE_MemMove(params[1].memref.buffer, secret, sizeof(secret));

out:
	/* A library call, so the compiler cannot drop it as a dead store. */
	TEE_MemFill(secret, 0, sizeof(secret));

	return res;
}

static TEE_Result lock_derivation(uint32_t param_types)
{
	if (param_types != TEE_PARAM_TYPES(TEE_PARAM_TYPE_NONE,
					   TEE_PARAM_TYPE_NONE,
					   TEE_PARAM_TYPE_NONE,
					   TEE_PARAM_TYPE_NONE))
		return TEE_ERROR_BAD_PARAMETERS;

	derivation_locked = true;
	IMSG("Derivation locked");

	return TEE_SUCCESS;
}

/* OP-TEE requires these entry points. This TA keeps no per-session state. */
TEE_Result TA_CreateEntryPoint(void)
{
	return TEE_SUCCESS;
}

void TA_DestroyEntryPoint(void)
{
}

TEE_Result TA_OpenSessionEntryPoint(uint32_t param_types,
				    TEE_Param params[TEE_NUM_PARAMS],
				    void **session)
{
	(void)param_types;
	(void)params;
	(void)session;

	return TEE_SUCCESS;
}

void TA_CloseSessionEntryPoint(void *session)
{
	(void)session;
}

TEE_Result TA_InvokeCommandEntryPoint(void *session, uint32_t cmd,
				      uint32_t param_types,
				      TEE_Param params[TEE_NUM_PARAMS])
{
	(void)session;

	switch (cmd) {
	case TA_AXE_LUKS_CMD_DERIVE_SECRET:
		return derive_secret(param_types, params);
	case TA_AXE_LUKS_CMD_LOCK:
		return lock_derivation(param_types);
	default:
		return TEE_ERROR_NOT_SUPPORTED;
	}
}
