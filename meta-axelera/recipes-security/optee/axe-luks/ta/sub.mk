# SPDX-License-Identifier: MIT

# global-incdirs-y puts these directories on the include path, so that the
# dev kit's own user_ta_header.c finds user_ta_header_defines.h, and both
# find the shared header in ../include.
global-incdirs-y += . ../include
srcs-y += axe_luks_ta.c
