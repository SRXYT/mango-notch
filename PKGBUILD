# Maintainer: Mango Notch contributors
# Installs the fullscreen-notch patch, its auto-rebuild hook, and builds
# the patched compositor via the hook machinery on mangowm upgrades.
# The patched binary itself is produced by update.sh (also run once
# manually after installing this package) so it always matches the
# installed mangowm version.

pkgname=mangowm-notch
pkgver=0.19.18
pkgrel=1
pkgdesc="Mango compositor fullscreen notch handling (auto-rebuilt on mangowm upgrades)"
arch=('aarch64' 'x86_64')
url="https://github.com/DreamMaoMao/mango"
license=('MIT')
depends=('mangowm' 'meson' 'ninja' 'git')
makedepends=()
source=("mango-fullscreen-notch.patch"
        "update.sh"
        "95-mango-notch.hook")
sha256sums=('SKIP' 'SKIP' 'SKIP')

package() {
	install -Dm0755 "$srcdir/update.sh" \
		"$pkgdir/usr/local/lib/mango-notch/update.sh"
	install -m0644 "$srcdir/mango-fullscreen-notch.patch" \
		"$pkgdir/usr/local/lib/mango-notch/mango-fullscreen-notch.patch"
	install -Dm0644 "$srcdir/95-mango-notch.hook" \
		"$pkgdir/etc/pacman.d/hooks/95-mango-notch.hook"
}
