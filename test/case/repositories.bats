# SPDX-License-Identifier: GPL-3.0-or-later
setup() {
    export HOME="$BATS_TEST_TMPDIR" XDG_STATE_HOME="$BATS_TEST_TMPDIR/state"
    export XDG_RUNTIME_DIR="$HOME/run" XDG_CONFIG_HOME="$HOME/config"
    export PACKARCH_UPDATE_LIBDIR="$PWD/src/lib" PATH="$HOME/bin:$PATH"
    export LC_ALL=C LANGUAGE=C
    export state="$XDG_STATE_HOME/packarch-update"
    mkdir -p "$state" "$HOME/bin" "$XDG_CONFIG_HOME/packarch-update" "$HOME/db/sync"
    printf 'NoColor\nNoAUR\nNoFlatpak\nNoNotification\n' > "$XDG_CONFIG_HOME/packarch-update/packarch-update.conf"
    echo 'previous' > "$state/last_updates_check_packages"
    echo 'previous' > "$state/last_updates_check"
    echo 1234 > "$state/last_updates_check_time"
    cat > "$HOME/bin/pacman-conf" <<'STUB'
#!/bin/bash
case $1 in
    --repo-list) printf 'cachyos-extra-znver4\ncore\n' ;;
    DBPath) echo "$HOME/db" ;;
esac
STUB
    cat > "$HOME/bin/checkupdates" <<'STUB'
#!/bin/bash
echo check >> "$HOME/calls"
case "$scenario" in
    bad)
        [ ! -f "$HOME/repaired" ] || exit 2
        mkdir -p "$CHECKUPDATES_DB/sync"
        touch "$CHECKUPDATES_DB/sync/cachyos-extra-znver4.db"{,.sig}
        exit 1 ;;
    network) exit 1 ;;
    timeout) exit 124 ;;
    *) exit 2 ;;
esac
STUB
    cat > "$HOME/bin/sudo" <<'STUB'
#!/bin/bash
echo "$*" >> "$HOME/calls"
[ "$fail_repair" != true ] || exit 1
[ "$1" != pacman ] || touch "$HOME/repaired"
STUB
    printf '#!/bin/bash\nexit 1\n' > "$HOME/bin/pacman-key"
    chmod +x "$HOME/bin/"*
}

@test "failed sync preserves the last successful check and never requests root in the background" {
    export scenario=bad
    run src/packarch-update.sh --check
    [ "$status" -eq 21 ]
    [[ "$output" == *"signature"* ]]
    [ "$(cat "$state/tray_icon")" = dialog-warning ]
    [ "$(cat "$state/last_updates_check_packages")" = previous ]
    [ "$(cat "$state/last_updates_check")" = previous ]
    [ "$(cat "$state/last_updates_check_time")" = 1234 ]
    [ "$(cat "$HOME/calls")" = check ]
}

@test "network errors are not mistaken for a signature problem or an empty list" {
    export scenario=network
    run src/packarch-update.sh --list
    [ "$status" -eq 21 ]
    [[ "$output" != *"signature"* && "$output" != *"No update available"* ]]
    [ "$(cat "$HOME/calls")" = check ]
}

@test "a bad local signature is reported even after a fresh successful sync" {
    touch "$HOME/db/sync/cachyos-extra-znver4.db"{,.sig}
    run src/packarch-update.sh --list
    [ "$status" -eq 21 ]
    [ "$(cat "$HOME/calls")" = check ]
}

@test "a subsequent successful check clears the warning" {
    echo dialog-warning > "$state/tray_icon"
    run src/packarch-update.sh --list
    [ "$status" -eq 7 ]
    [ "$(cat "$state/tray_icon")" = packarch-update-yellow ]
    [ ! -s "$state/last_updates_check_packages" ]
}

@test "timeout still lists cached updates" {
    export scenario=timeout
    run src/packarch-update.sh --list
    [ "$status" -eq 0 ]
    [[ "$output" == *"previous"* ]]
}

# Exercise the foreground flow in a pseudo-terminal, without running cleanup
# operations or launching any system package manager.
interactive_check() {
    printf '%s\n\n' "$1" | script -qec 'bash -c '\''name=packarch-update; libdir=$PACKARCH_UPDATE_LIBDIR; source "$libdir/config.sh"; source "$libdir/common.sh"; su_cmd=sudo; source "$libdir/check_updates.sh"'\''' /dev/null
}

@test "a confirmed repair refreshes once and retries with a fresh check" {
    export scenario=bad
    run interactive_check y
    [ "$status" -eq 0 ]
    [ "$(cat "$HOME/calls")" = $'check\npackarch-mirrors --repair\npacman -Syyu\ncheck' ]
}

@test "declining repair does not invoke sudo" {
    export scenario=bad
    run interactive_check n
    [ "$status" -eq 21 ]
    [ "$(cat "$HOME/calls")" = check ]
}

@test "no upgrade takes place if no verified mirror is available" {
    export scenario=bad fail_repair=true
    run interactive_check y
    [ "$status" -eq 21 ]
    [ "$(cat "$HOME/calls")" = $'check\npackarch-mirrors --repair' ]
}
