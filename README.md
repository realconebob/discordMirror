# Discord Mirror

## Because Discord Cares (Not)

Discord Mirror is built on top of an rss mirror, and retooled to use the Discord API to grab the lastest linux deb file. If a new version is found, it is downloaded and made available in a local deb file repository for use with apt

### DEPENDENCIES

- env: Shebangs and splitting arguments
- bash: Scripts use bash features
- wget: Fetches `.deb` files from Discord
- dpkg-dev: Supplies scripts used to generate `Release` and `Packages.gz` files
- cron: Periodically checks for new `.deb` files
- git: Automatically fetch updates

### SECURITY

This script creates a folder (`/opt/discordMirror/debs/`) which is unconditionally trusted by apt. The root folder (`/opt/discordMirror`) is owned by the user "`nobody`", which has no permissions and can't be edited by anyone without root permissions. If someone were to get access to the nobody user, and then insert a url to a malicious deb package in the urls file in the discordMirror folder, they could potentially mimick another package and trick you into installing it. This is possible as some programs - such as web servers - run with the nobody user. However, the average desktop linux user likely won't be vulnerable. Getting access to the nobody user is not as useful as getting access to an actual user, and it's definitely nowhere near as bad as getting root, but I've included this warning as it may still be a hazard

### INSTALLING

```bash
git clone https://github.com/realconebob/discordMirror.git
cd discordMirror
sudo ./install.bash
sudo apt update && sudo apt install discord
```

Running `install.bash` as root copies this directory into `/opt/`, writes a .list file into `/etc/apt/sources.list.d/` to create the trivial repo, and adds an cron tab to check for new deb files. Once installed, everything should run in the background without the need to intervene

### UPDATING

While this is not a project I am actively maintaining on a regular basis, I do occasionally add features or rework things. These changes will be fetched automatically by a cronjob, but if you want to manually check for updates, you can do so by running the `updateApp.bash` script

```bash
cd /opt/discordMirror
./updateApp.bash
```

### USAGE

```bash
# Note: This is optional, it is likely that you will never have to run these scripts
cd /opt/discordMirror
./updateFeeds.bash          # Fetches most recent discord deb, runs dpkg to build packages file
./scripts/debUpdate.bash    # Just runs dpkg
```

`updateFeeds.bash` fetches the `.deb` file from Discord and places it in the '`debs`' folder, while `debUpdate.bash` creates a '`Release`' and '`Packages.gz`' file for apt. If an update fails for any reason, running these commands may provide insight as to why

None of the scripts in this project ever run apt. It simply provides the deb files for apt to use. It is on the user to update their package archive and install any new packages when they release
