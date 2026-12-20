#!/bin/bash
# Install the Mango fullscreen-notch patch, its auto-rebuild-on-update
# hook, and build the patched compositor for the installed mangowm version.
# Requires: Arch-based distro with pacman, mangowm, meson, ninja, git, gcc.
set -euo pipefail

cd "$(dirname "$0")"
SUDO=$(command -v sudo || command -v doas || true)
[[ -n $SUDO ]] || { echo "need sudo or doas" >&2; exit 1; }

command -v pacman >/dev/null || { echo "this installer targets Arch/pacman systems" >&2; exit 1; }
pacman -Q mangowm >/dev/null 2>&1 || { echo "mangowm is not installed" >&2; exit 1; }
for tool in meson ninja git gcc; do
	command -v "$tool" >/dev/null ||
		{ echo "missing build tool: $tool (pacman -S meson ninja base-devel)" >&2; exit 1; }
done

echo "==> installing update script, patch and ALPM hook"
$SUDO install -Dm0755 update.sh /usr/local/lib/mango-notch/update.sh
$SUDO install -m0644 mango-fullscreen-notch.patch \
	/usr/local/lib/mango-notch/mango-fullscreen-notch.patch
$SUDO install -Dm0644 95-mango-notch.hook /etc/pacman.d/hooks/95-mango-notch.hook

echo "==> building patched Mango for $(pacman -Q mangowm | awk '{print $2}')..."
$SUDO /usr/local/lib/mango-notch/update.sh

echo "==> done. Log off and back in, then check: /usr/local/bin/mango -v"
echo "    (a commit hash suffix instead of 'release' means the patch is active)"
echo "    Fullscreen windows will sit below the notch with a black strip on top."
echo "    Uninstall with ./uninstall.sh; rebuild log: /var/log/mango-notch-update.log"
