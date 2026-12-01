#!/usr/bin/env -S bash
set -euo pipefail

# === cronAppUpdate.bash ===
# Occasionally updates from github, in a cron-friendly fashion

TIMESTAMP_NAME="appUpdate.timestamp"
CHECKTIME="$((60*24*7))" # Time in minutes
FINDSTAMP="find . -maxdepth 1 -iname $TIMESTAMP_NAME -mmin +$((CHECKTIME))"
UPDATEAPP_LOC="../updateApp.bash"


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

function asNobody() {
    if [[ "$(whoami)" != "nobody" ]]; then
        sudo -u nobody /usr/bin/env -S bash "$FILENAME" "$@"
        exit $?
    fi

    return 0;
}

# Check to see if there's an old timestamp, any timestamp, or if the user is forcing an update
function checkTimestamp() {
    if [ $# -lt 1 ]; then
        set -- noop
    fi

    retval=0
    if [ -n "$($FINDSTAMP)" ] || [ ! -f $TIMESTAMP_NAME ] || [[ "$1" =~ -[fF] ]]; then
        TSCONTENTS="Github update check STATUS on: $(date +'%A, %b %d (%D) @ %T')"

        if ! $UPDATEAPP_LOC; then
            TSCONTENTS="${TSCONTENTS/STATUS/FAILURE}"
            retval=1
        else
            TSCONTENTS="${TSCONTENTS/STATUS/SUCCESS}"
        fi

        echo "$TSCONTENTS" | tee -a $TIMESTAMP_NAME && \
        tail -n 5 $TIMESTAMP_NAME | tee $TIMESTAMP_NAME 1>/dev/null
    fi

    return $((retval))
}

runInLocal "$@" && \
    asNobody "$@" && \
    checkTimestamp "$@"