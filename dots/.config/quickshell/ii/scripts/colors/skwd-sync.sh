#!/usr/bin/env bash
# Keeps ii in sync with skwd-wall (https://github.com/liixini/skwd-wall).
# Register it as a skwd-wall post-processing hook in ~/.config/skwd-wall-v2/config.json:
#   "postProcessing": [{ "command": "~/.config/quickshell/ii/scripts/colors/skwd-sync.sh %type% %path% %thumb%" }]
#
# skwd-wall draws the wallpaper; this script only hands ii a still image of it, so ii can
# generate its colours (shell, terminal, GTK, KDE) and show it on the lock screen.
# Videos and Wallpaper Engine scenes use skwd's thumbnail as that still image.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
wp_type="$1"
path="$2"
thumb="$3"

image="$thumb"
[[ -z "$image" || ! -f "$image" ]] && [[ "$wp_type" == "static" ]] && image="$path"
if [[ -z "$image" || ! -f "$image" ]]; then
    echo "[skwd-sync] No still image for $wp_type wallpaper '$path', skipping" >&2
    exit 0
fi

SKWD_SYNC=1 exec "$SCRIPT_DIR/switchwall.sh" --image "$image"
