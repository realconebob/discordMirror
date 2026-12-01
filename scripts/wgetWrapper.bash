#!/usr/bin/env -S bash
set -euo pipefail

# === wgetWrapper.bash ===
# Simple wrapper to make using wget in other files easier

LOC_WGETBIN="/usr/bin/wget"
LOC_WGETRC="./wgetrc"

function grabRSS() {
    # Check if there's a system install of wget
    if [ -x "$LOC_WGETBIN" ]; then
        loc_wget="$LOC_WGETBIN"
    else
        echo "No system install of wget found. Please install wget" 1>&2
        return 1
    fi

    wget="$loc_wget --config $LOC_WGETRC $2 $1"
    echo "${wget}" && $wget

    return $?
}

# TODO: Figure out if this is actually necessary
function doOpts() {
    if (( $# == 1 )); then
        url="$1"
        grabRSS "$url"
        return $?

    elif (( $# > 1 )); then
        # TODO: This is spooky. REALLY need to figure out if this is needed
        eval "url=\$$(($#))"

        extrasettings=""
        for ((i=1;i<$#;i++)); do
            eval "extrasettings+=\ \$$i"
        done

        grabRSS "$url" "$extrasettings"
        return $?

    else
        echo "Please enter the url to an RSS feed" 1>&2

    fi

    return 1
}

doOpts "$@"