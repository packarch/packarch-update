#!/bin/bash

# config.sh: Check options set in the packarch-update.conf configuration file
# https://github.com/Antiz96/arch-update
# SPDX-License-Identifier: GPL-3.0-or-later

# Define the path to the packarch-update.conf configuration file
# shellcheck disable=SC2154
config_file="${XDG_CONFIG_HOME:-${HOME}/.config}/${name}/${name}.conf"

# Packarch-Update replaces Cachy-Update (installed as "arch-update"): take over its configuration file if there is no own one yet
old_config_file="${XDG_CONFIG_HOME:-${HOME}/.config}/arch-update/arch-update.conf"
if [ ! -e "${config_file}" ] && [ -f "${old_config_file}" ]; then
	mkdir -p "${config_file%/*}" && cp "${old_config_file}" "${config_file}" 2> /dev/null
fi
unset old_config_file

# Check options in the packarch-update.conf configuration file if it exists
if [ -f "${config_file}" ]; then
	# Check the "NoColor" option in packarch-update.conf
	# shellcheck disable=SC2034
	no_color=$(grep -Eq '^[[:space:]]*NoColor[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "NoVersion" option in packarch-update.conf
	# shellcheck disable=SC2034
	no_version=$(grep -Eq '^[[:space:]]*NoVersion[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "NoAUR" option in packarch-update.conf
	# shellcheck disable=SC2034
	no_aur=$(grep -Eq '^[[:space:]]*NoAUR[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "NoFlatpak" option in packarch-update.conf
	# shellcheck disable=SC2034
	no_flatpak=$(grep -Eq '^[[:space:]]*NoFlatpak[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "NoNotification" option in packarch-update.conf
	# shellcheck disable=SC2034
	no_notification=$(grep -Eq '^[[:space:]]*NoNotification[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "NoALHPCheck" option in packarch-update.conf
	# shellcheck disable=SC2034
	no_alhp_check=$(grep -Eq '^[[:space:]]*NoALHPCheck[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "ShowNews" option in packarch-update.conf
	# shellcheck disable=SC2034
	news_before_update=$(grep -Eq '^[[:space:]]*ShowNews[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "AskCleanup" option in packarch-update.conf
	# shellcheck disable=SC2034
	ask_cleanup=$(grep -Eq '^[[:space:]]*AskCleanup[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "NewsNum" option in packarch-update.conf
	# shellcheck disable=SC2034
	news_num=$(grep -E '^[[:space:]]*NewsNum[[:space:]]*=[[:space:]]*[1-9][0-9]*[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "NewsTimeout" option in packarch-update.conf
	# shellcheck disable=SC2034
	news_timeout=$(grep -E '^[[:space:]]*NewsTimeout[[:space:]]*=[[:space:]]*[0-9][0-9]*[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "UpdateCheckTimeout" option in packarch-update.conf
	# shellcheck disable=SC2034
	update_check_timeout=$(grep -E '^[[:space:]]*UpdateCheckTimeout[[:space:]]*=[[:space:]]*[0-9][0-9]*[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "AURHelper" option in packarch-update.conf
	# shellcheck disable=SC2034
	aur_helper=$(grep -E '^[[:space:]]*AURHelper[[:space:]]*=[[:space:]]*(paru|yay|pikaur)[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "PrivilegeElevationCommand" option in packarch-update.conf
	# shellcheck disable=SC2034
	su_cmd=$(grep -E '^[[:space:]]*PrivilegeElevationCommand[[:space:]]*=[[:space:]]*(sudo|sudo-rs|doas|run0)[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "KeepOldPackages" option in packarch-update.conf
	# shellcheck disable=SC2034
	old_packages_num=$(grep -E '^[[:space:]]*KeepOldPackages[[:space:]]*=[[:space:]]*[0-9]+[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "KeepUninstalledPackages" option in packarch-update.conf
	# shellcheck disable=SC2034
	uninstalled_packages_num=$(grep -E '^[[:space:]]*KeepUninstalledPackages[[:space:]]*=[[:space:]]*[0-9]+[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "DiffProg" option in packarch-update.conf
	# shellcheck disable=SC2034
	diff_prog=$(grep -E '^[[:space:]]*DiffProg[[:space:]]*=[[:space:]]*[^[:space:]].*[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

	# Check the "ShowTrayWhenRelevant" option in packarch-update.conf
	# shellcheck disable=SC2034
	show_tray_when_relevant=$(grep -Eq '^[[:space:]]*ShowTrayWhenRelevant[[:space:]]*$' "${config_file}" 2> /dev/null && echo "true")

	# Check the "TrayUpdatesPerPage" option in packarch-update.conf
	# shellcheck disable=SC2034
	tray_updates_per_page=$(grep -E '^[[:space:]]*TrayUpdatesPerPage[[:space:]]*=[[:space:]]*[0-9][0-9]*[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "TrayIconStyle" option in packarch-update.conf
	# shellcheck disable=SC2034
	tray_icon_style=$(grep -E '^[[:space:]]*TrayIconStyle[[:space:]]*=[[:space:]]*(yellow|blue|light|dark)[[:space:]]*$' "${config_file}" 2> /dev/null | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "CheckInterval" option in packarch-update.conf
	# shellcheck disable=SC2034
	check_interval=$(grep -E '^[[:space:]]*CheckInterval[[:space:]]*=[[:space:]]*[1-9][0-9]*(min|h|d)[[:space:]]*$' "${config_file}" 2> /dev/null | tail -n 1 | awk -F '=' '{print $2}' | tr -d '[:space:]')

	# Check the "ColorblindMode" option in packarch-update.conf
	# shellcheck disable=SC2034
	colorblind_mode=$(grep -Eq '^[[:space:]]*ColorblindMode[[:space:]]*$' "${config_file}" 2> /dev/null && echo "-cb")
fi

# Set the default / fallback value for options that require it (if the packarch-update.conf configuration file doesn't exists, if the concerned option is commented or if the set value is invalid) 
[ -z "${news_num}" ] && news_num="5"
[ -z "${news_timeout}" ] && news_timeout="10"
[ -z "${update_check_timeout}" ] && update_check_timeout="30"
[ -z "${old_packages_num}" ] && old_packages_num="3"
[ -z "${uninstalled_packages_num}" ] && uninstalled_packages_num="0"
[ -z "${tray_updates_per_page}" ] && tray_updates_per_page="0"
[ -z "${tray_icon_style}" ] && tray_icon_style="yellow"
# Must match the "OnUnitActiveSec" value of res/systemd/packarch-update.timer
default_check_interval="10min"
[ -z "${check_interval}" ] && check_interval="${default_check_interval}"
