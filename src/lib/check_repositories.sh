#!/bin/bash

# Distinguish a failed sync from checkupdates' "no updates" exit code (2).
# SPDX-License-Identifier: GPL-3.0-or-later

# checkupdates hides pacman's diagnostics. Check the actual downloaded pairs,
# without parsing localized errors or assuming every network error is a bad key.
cachyos_signature_failed() {
	local directory=$1 repo db
	while IFS= read -r repo; do
		[[ $repo == cachyos || $repo == cachyos-* ]] || continue
		db="${directory}/${repo}.db"
		if [[ -f $db && -f $db.sig ]] && ! pacman-key --verify "$db.sig" "$db" &>/dev/null; then
			return 0
		fi
	done < <(pacman-conf --repo-list)
	return 1
}

check_failed() {
	# shellcheck disable=SC2154
	echo dialog-warning > "${statedir}/tray_icon"
	error_msg "$(eval_gettext "Package update check failed. The previous results have been kept.\n")"
	[[ $interactive_upgrade ]] && quit_msg
	exit 21
}

fetch_updates() {
	# shellcheck disable=SC2154
	checkupdates_db_tmpdir=$(mktemp -d "${checkupdates_db_tmpdir_prefix}XXXXX") || check_failed
	# shellcheck disable=SC2154,SC2034
	packages=$(CHECKUPDATES_DB="${checkupdates_db_tmpdir}" timeout "${update_check_timeout}" checkupdates --nocolor)
	packages_exit_code=$?
}

# Only a full, foreground update may request root privileges. A successful
# temporary sync can still leave pacman's own database with a stale signature.
interactive_upgrade=""
# shellcheck disable=SC2154
if [[ -t 0 && ( -z $option || $option == -d || $option == --devel ) ]]; then
	interactive_upgrade=true
fi
fetch_updates
if { [[ $packages_exit_code == 1 ]] && cachyos_signature_failed "${checkupdates_db_tmpdir}/sync"; } ||
	cachyos_signature_failed "$(pacman-conf DBPath)/sync"; then
	warning_msg "$(eval_gettext "Could not verify a CachyOS database signature.\n")"
	[[ $interactive_upgrade ]] || check_failed
	ask_msg "$(eval_gettext "Check the CachyOS mirrors and run pacman -Syyu? [y/N]")"
	# shellcheck disable=SC2154
	case "${answer}" in
		"$(eval_gettext "Y")"|"$(eval_gettext "y")")
			# shellcheck disable=SC2154
			"${su_cmd}" packarch-mirrors --repair || check_failed
			"${su_cmd}" pacman -Syyu || check_failed
			# Retry the check once with a fresh temporary database.
			rm -rf -- "${checkupdates_db_tmpdir}"
			fetch_updates
			;;
		*) check_failed ;;
	esac
fi

case $packages_exit_code in
	0|2) ;;
	124)
		warning_msg "$(eval_gettext "Unable to retrieve Packages updates (request timeout)\n")"
		warning_msg "$(eval_gettext "Your mirrors may be too slow, you can rank them with '\${name} --mirrors' (or from the \"Rank mirrors\" entry of the systray applet)\n")"
		# Keep the existing fallback to cached packages after a timeout.
		[[ -s ${statedir}/last_updates_check_packages ]] || check_failed
		unset packages
		# shellcheck disable=SC2034
		packages_timeout="true"
		;;
	*) check_failed ;;
esac
