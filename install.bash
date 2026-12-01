#!/usr/bin/env -S bash
set -euo pipefail

# === install.bash ===
# Installs discordMirror into /opt/, creates a crontab to update the file, and creates a .list so apt can
# install the deb. This script should be run as root

OPT_LOC="/opt/discordMirror"
ENV_LOC="/usr/bin/env"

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

function checkInstalled() {
    if [ -d "$OPT_LOC" ]; then
        echo "DiscordMirror is already installed" 1>&2
        return 1
    fi

    return 0
}

function checkRoot() {
    if [[ "$(whoami)" != "root" ]]; then
        echo "This script must be ran as root"

        sudo -u root "$ENV_LOC" bash "$FILENAME"
        exit $?
    fi

    return 0
}

function installDM() {
    # Move folder to /opt/ and make it owned by "nobody", a generic unprivileged user
    cp -rvf "$PATHTO" "$OPT_LOC" && \
        chown -R nobody:nogroup "$OPT_LOC" && \

        # Install a .list file into /etc/apt/sources.list.d/
        echo -ne "deb [trusted=yes] file:/opt/discordMirror/debs ./\n" | tee "/etc/apt/sources.list.d/discordMirror.list" && \

        # Install an Apt pre-update hook in /etc/apt/apt.conf.d/
        echo -ne "APT::Update::Pre-Invoke {\"/opt/discordMirror/cron/cronUpdate.bash\";};\n" | tee "/etc/apt/apt.conf.d/1000discordUpdate" && \

        # Install a crontab for the nobody user to occasionally fetch packages
            # TODO: Run a check to make sure that if reinstallation is forced this rule is not duplicated
        (crontab -u nobody -l 2>/dev/null; echo -ne "0 */3 * * * /usr/bin/bash -S bash /opt/discordMirror/cron/cronUpdate.bash\n") | crontab -u nobody - && \
        (crontab -u nobody -l 2>/dev/null; echo -ne "0 */3 * * * /usr/bin/bash -S bash /opt/discordMirror/cron/cronAppUpdate.bash\n") | crontab -u nobody - && \
        echo "Installed!";

    return 0
}

runInLocal && \
    checkInstalled && \
    checkRoot && \
    installDM;

exit $?