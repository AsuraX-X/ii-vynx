#!/bin/sh
# Run by spicetify.hook after Spotify or Spicetify is installed or upgraded (as root).
# pacman passes the matched package names on stdin (NeedsTargets).
# - Spotify changed: the update reset /opt/spotify to root-owned read-only and replaced the patched
#   files, so give Spicetify write access back, drop the old version's backup, back up and apply.
# - Only Spicetify changed: Spotify is still patched and its backup still valid, so just re-apply.

mode=spicetify
grep -qx spotify && mode=spotify # One package name per line on stdin

command -v spicetify >/dev/null || exit 0

if [ "$mode" = spotify ]; then
    chmod a+wr /opt/spotify
    chmod -R a+wr /opt/spotify/Apps
    steps='spicetify -q clear; spicetify -q -n backup apply'
else
    steps='spicetify -q -n apply || spicetify -q -n restore backup apply'
fi

for cfg in /home/*/.config/spicetify/config-xpui.ini; do
    [ -f "$cfg" ] || continue
    user=$(stat -c %U "$cfg")
    home=$(getent passwd "$user" | cut -d: -f6)
    # -n: don't launch Spotify from a pacman transaction
    if runuser -u "$user" -- env HOME="$home" XDG_CONFIG_HOME="$home/.config" sh -c "$steps"; then
        echo "Spicetify re-applied for $user"
    else
        echo "Spicetify re-apply failed for $user. Run as $user: spicetify restore backup apply"
    fi
done
exit 0
