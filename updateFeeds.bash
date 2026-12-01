#!/usr/bin/env -S bash
set -euo pipefail

# === updateFeeds.bash ===
# Originally designed to update rss feeds, now updates deb files. Downloads the latest discord.deb file
# and updates the trivial repo in /debs/


# Update feeds
GRABFEEDS_LOC="./scripts/grabFeeds.bash"
DEBUPDATE_LOC="./scripts/debUpdate.bash"
DEBCLEAN_LOC="./scripts/debClean.bash"

SOMEWHAT_REALDIR="$(realpath "$0")"
FILENAME="${SOMEWHAT_REALDIR##*/}"
PATHTO="${SOMEWHAT_REALDIR/$FILENAME/}"

function runInLocal() {
    if [[ "$(pwd)/" != "$PATHTO" ]]; then
        (cd "$PATHTO" && bash "$FILENAME")
        exit $?
    fi

    return 0
}

function asNobody() {
    if [[ "$(whoami)" != "nobody" ]]; then
        sudo -u nobody /usr/bin/env -S bash "$FILENAME"
        exit $?
    fi

    return 0;
}

# Grab feeds & generate index
runInLocal && \
    asNobody && \
    $GRABFEEDS_LOC && \
    $DEBCLEAN_LOC && \
    $DEBUPDATE_LOC;

exit $?
