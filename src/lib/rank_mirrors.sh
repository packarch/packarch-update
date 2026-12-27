#!/bin/bash

# rank_mirrors.sh: Rank the mirrors by speed and update the mirrorlists (via "cachyos-rate-mirrors")
# https://github.com/packarch/packarch-update
# SPDX-License-Identifier: GPL-3.0-or-later

if ! command -v cachyos-rate-mirrors > /dev/null; then
	error_msg "$(eval_gettext "The cachyos-rate-mirrors package is required to rank mirrors\n")" && quit_msg
	exit 19
fi

main_msg "$(eval_gettext "Ranking mirrors (this can take a few minutes)...\n")"

# shellcheck disable=SC2154
if ! "${su_cmd}" packarch-mirrors --rank; then
	echo
	error_msg "$(eval_gettext "An error has occurred while ranking mirrors\n")" && quit_msg
	exit 20
fi

echo
info_msg "$(eval_gettext "Mirrors have been ranked\n")"
quit_msg
