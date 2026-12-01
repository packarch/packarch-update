#!/bin/bash

# set_interval.sh: Display or set the interval between automated update checks ("CheckInterval" option)
# https://github.com/packarch/packarch-update
# SPDX-License-Identifier: GPL-3.0-or-later

# shellcheck disable=SC2154
interval="${2}"

# Without a value, display the current interval
if [ -z "${interval}" ]; then
	info_msg "$(eval_gettext "Current interval between automated update checks: \${check_interval}")"
	exit 0
fi

if ! [[ "${interval}" =~ ^[1-9][0-9]*(min|h|d)$ ]]; then
	error_msg "$(eval_gettext "Invalid interval: '\${interval}'\nExpected a whole number followed by min, h or d (e.g. 30min, 2h, 1d)")"
	exit 1
fi

# Generate the configuration file from the example one if it doesn't exist yet
if [ ! -f "${config_file}" ]; then
	# shellcheck source=src/lib/gen-config.sh
	source "${libdir}/gen-config.sh"
fi

# Set the "CheckInterval" option: the first existing (possibly commented) occurrence is replaced and the other ones are removed
if grep -Eq '^[[:space:]]*#?[[:space:]]*CheckInterval[[:space:]]*=' "${config_file}"; then
	awk -v line="CheckInterval=${interval}" '
		/^[[:space:]]*#?[[:space:]]*CheckInterval[[:space:]]*=/ { if (!done) { print line; done = 1 }; next }
		{ print }
	' "${config_file}" > "${config_file}.tmp" && mv -f "${config_file}.tmp" "${config_file}" || exit 1
else
	echo "CheckInterval=${interval}" >> "${config_file}" || exit 1
fi

# Apply it to the timer of the automated update checks right away
check_interval="${interval}"
# shellcheck source=src/lib/check_interval.sh
source "${libdir}/check_interval.sh"

info_msg "$(eval_gettext "The interval between automated update checks has been set to \${check_interval}")"
