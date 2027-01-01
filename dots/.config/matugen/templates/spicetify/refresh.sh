#!/usr/bin/env bash
# matugen post_hook for the Spicetify theme. A script rather than an inline command because
# matugen runs hooks with $SHELL, which may be fish (e.g. under skwd-walld).
# Only touches Spotify when the ii theme is active; Spotify shows it on its next start.
command -v spicetify >/dev/null || exit 0
grep -qE '^current_theme *= *ii$' "${XDG_CONFIG_HOME:-$HOME/.config}/spicetify/config-xpui.ini" || exit 0
spicetify refresh > "${XDG_CACHE_HOME:-$HOME/.cache}/spicetify-refresh.log" 2>&1
