#!/usr/bin/env bash

UPWORK=${UPWORK:-$(which upwork)}

if [ -z "$DISPLAY" ]; then
    echo "Looks like Xwayland is not available!"
    exit 1
fi
if [ -z "$WAYLAND_DISPLAY" ]; then
    echo "This wrapper is not needed when running in X11 environment!"
    echo
    # safely fallthrough
    exec "$UPWORK" "$@"
fi

# export command to be used for screenshots.
# This can be edited with your favourite tool as long
# as the very next argument of the command is the file path to be written to.
# example : `flameshot full -p <path>` would be `flameshot full -p`
# If not set, the first command below that takes a test screenshot is used.
try_screenshot() {
    command -v "${1%% *}" >/dev/null || return 1
    local file magic
    file=$(mktemp -u -p "${XDG_RUNTIME_DIR:-/tmp}" --suffix=.png) || return 1
    # run it the same way the .so does: through the user's shell
    timeout 10 "${SHELL:-/bin/sh}" -c "exec $1 $file" >/dev/null 2>&1 &&
        LC_ALL=C read -r -N 4 magic < "$file"
    rm -f "$file"
    # the file must be a PNG image
    [ "$magic" = $'\x89PNG' ]
}
if [ -z "$UPWORK_SCREENSHOT_COMMAND" ]; then
    for command in "flameshot full -p" "spectacle -b -n -f -o" "grim" "gnome-screenshot -f"; do
        try_screenshot "$command" && export UPWORK_SCREENSHOT_COMMAND=$command && break
    done
    if [ -z "$UPWORK_SCREENSHOT_COMMAND" ]; then
        message="Upwork was not started: none of flameshot, spectacle, grim or gnome-screenshot could take a screenshot. Install one, or set UPWORK_SCREENSHOT_COMMAND."
        echo "$message" >&2
        notify-send -u critical "Upwork (Wayland)" "$message" 2>/dev/null
        exit 1
    fi
fi

# override session type detection
export XDG_SESSION_TYPE=x11
# save real wayland display for our .so to use
export WAYLAND_DISPLAY_REAL=$WAYLAND_DISPLAY
# make upwork run in Xorg mode, not Wayland mode
export WAYLAND_DISPLAY=
# load our .so
export LD_PRELOAD=$(dirname "$(realpath "$0")")/gdk-screenshotter.so
# enable debug logging
#LOG4JS_CONFIG=debug.json
exec "$UPWORK" "$@"
