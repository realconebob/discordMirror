#!/usr/bin/env -S bash
set -euo pipefail

# === updateApp.bash ===
# Updates the contents of the program once installed

OPT_LOC="/opt/discordMirror"
GIT_LOC="/usr/bin/git"
GITSTUB_LOC="./.gitremoteadded"

SOMEWHAT_REALDIR="$(realpath "$0")"
FILENAME="${SOMEWHAT_REALDIR##*/}"
PATHTO="${SOMEWHAT_REALDIR/$FILENAME/}"

function runInLocal() {
    if [[ "$(pwd)/" != "$PATHTO" ]]; then
        (cd "$PATHTO" && bash "$FILENAME" "$@")
        exit $?
    fi

    return 0
}

function checkInstalled() {
    if [ ! -d "$OPT_LOC" ]; then
        echo "DiscordMirror has not been installed yet, not updating" 1>&2
        return 1
    fi

    return 0
}

function asNobody() {
    if [[ "$(whoami)" != "nobody" ]]; then
        sudo -u nobody /usr/bin/env -S bash "$FILENAME" "$@"
        exit $?
    fi

    return 0
}

function checkGit() {
    if [ ! -f "$GIT_LOC" ]; then
        echo "Could not find a system git install, not updating..." 1>&2
        return 1
    fi

    # This makes it so that if you say, copied the repo with an ssh key, pulling will still work
    if [ ! -f "$GITSTUB_LOC" ]; then
        git remote add updater "https://github.com/realconebob/discordMirror.git" && \
        git fetch updater && \
        git branch --set-upstream-to=updater/main && \
        touch "$GITSTUB_LOC"
    fi

    return 0
}

function updateGit() {
    # Not sure why you'd make local changes in the /opt/ folder, but hey, if you do I don't want to overwrite them
    git pull --ff-only

    return $?
}

runInLocal "$@" && \
    checkInstalled && \
    asNobody "$@" && \
    checkGit && \
    updateGit

exit $?