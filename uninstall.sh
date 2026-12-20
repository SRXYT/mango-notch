#!/bin/bash
# Remove the Mango fullscreen-notch patch, hook, and shadow binary.
# The stock mangowm package binary in /usr/bin takes over again at next login.
set -euo pipefail

SUDO=$(command -v sudo || command -v doas || true)
[[ -n $SUDO ]] || { echo "need sudo or doas" >&2; exit 1; }

$SUDO rm -f /etc/pacman.d/hooks/95-mango-notch.hook
$SUDO rm -rf /usr/local/lib/mango-notch
$SUDO rm -f /usr/local/bin/mango
echo "removed. Log off and back in to return to the stock Mango binary."
