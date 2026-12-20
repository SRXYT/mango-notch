#!/bin/bash
# Rebuild the fullscreen-notch-patched Mango from the installed mangowm
# package's upstream version and install it to /usr/local/bin/mango
# (which shadows /usr/bin/mango in the greetd session PATH).
# Invoked by the 95-mango-notch ALPM hook after mangowm upgrades, and
# runnable manually. Never fails the calling transaction: on any error
# it keeps the previously installed patched binary and exits 0.
set -uo pipefail

LOG=/var/log/mango-notch-update.log
SRC=/var/cache/mango-notch/src
PATCH=/usr/local/lib/mango-notch/mango-fullscreen-notch.patch
DEST=/usr/local/bin/mango
REPO=https://github.com/DreamMaoMao/mango.git

exec >>"$LOG" 2>&1
echo "=== $(date -Is) mango-notch update ==="

fail() {
	echo "ERROR: $*"
	echo "keeping existing $DEST"
	exit 0
}

version=$(pacman -Q mangowm 2>/dev/null | awk '{print $2}' | cut -d- -f1)
[[ -n $version ]] || fail "cannot determine mangowm version"
echo "target mangowm version: $version"

for tool in meson ninja git gcc pkg-config; do
	command -v "$tool" >/dev/null || fail "build tool missing: $tool"
done
[[ -f $PATCH ]] || fail "patch file missing: $PATCH"

BUILD=/var/cache/mango-notch/build-$version
mkdir -p /var/cache/mango-notch || fail "cannot create cache dir"

if [[ ! -d $SRC/.git ]]; then
	echo "cloning mango source..."
	git clone "$REPO" "$SRC" || fail "clone failed"
fi
cd "$SRC" || fail "cannot cd to $SRC"

git fetch --tags origin || fail "git fetch failed"
git checkout -f "$version" || fail "checkout of tag $version failed"
git clean -fdx >/dev/null 2>&1 || true

git apply --check "$PATCH" || fail "patch does not apply cleanly to $version"
git apply "$PATCH" || fail "patch failed on $version"
echo "patch applied to $version"

rm -rf "$BUILD"
meson setup "$BUILD" --prefix=/usr/local || fail "meson setup failed"
ninja -C "$BUILD" mango || fail "build failed"

install -m 0755 "$BUILD/mango" "$DEST" || fail "install failed"
echo "installed patched mango $version to $DEST"
"$DEST" -v || true
