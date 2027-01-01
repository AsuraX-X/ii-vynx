#!/bin/sh
# Run by spicetify.hook after Spotify is installed or upgraded (as root).
# A Spotify update resets /opt/spotify to root-owned read-only and replaces the patched files,
# so give Spicetify write access back and re-apply it for every user who has a Spicetify config.

command -v spicetify >/dev/null || exit 0

chmod a+wr /opt/spotify
chmod -R a+wr /opt/spotify/Apps

for cfg in /home/*/.config/spicetify/config-xpui.ini; do
    [ -f "$cfg" ] || continue
    user=$(stat -c %U "$cfg")
    home=$(getent passwd "$user" | cut -d: -f6)
    # The old backup belongs to the previous Spotify version: clear it, back up the new one, apply.
    # -n: don't launch Spotify from a pacman transaction.
    if runuser -u "$user" -- env HOME="$home" XDG_CONFIG_HOME="$home/.config" \
        sh -c 'spicetify -q clear; spicetify -q -n backup apply'; then
        echo "Spicetify re-applied for $user"
    else
        echo "Spicetify re-apply failed for $user. Run as $user: spicetify restore backup apply"
    fi
done
exit 0
