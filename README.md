# mango-notch

Fullscreen windows on notched displays (e.g. MacBook Air/Pro) sit below
the camera notch with a black strip on top — like macOS — instead of
covering the notch. Normal/tiled/maximized windows are unaffected and
keep using the area beside the notch.

## What it does

Patch to [Mango](https://github.com/DreamMaoMao/mango) (0.19.x):

- Reads the kernel's DRM cutout geometry
  (`/sys/class/drm/card*-<connector>/cutout_geometry`, native panel
  pixels) at output setup. On kernels without that ABI (most non-Aurora
  kernels) everything is a no-op.
- Fullscreen geometry is inset below the notch rows (compositor toggle,
  app-requested fullscreen, floating and scroller layouts, XWayland
  included via the normal configure path).
- While a fullscreen client is visible, an opaque black rect covers the
  notch strip (macOS paints this strip black; otherwise the bar and
  wallpaper show through).
- Bonus behavior in the same patch: exiting fullscreen with the
  `togglefullscreen` keybind lands maximized instead of restoring the
  previous tile proportion. Drop the `src/dispatch/bind.c` hunk from the
  patch if you don't want that.
- Square bottom corners on panels with square bottoms: when a window
  reaches the bottom work-area edge and the kernel reports zero panel
  bottom corner radii (e.g. MacBook panels: `corner_radius 34 34 0 0`),
  its bottom corners are squared to match the bezel instead of leaving
  a rounded reveal. Floating windows keep all-over rounding.
- Optional config `gap_outer_top` (unset = same as
  `gap_outer_vertical`; may be negative to overlap the exclusive
  zone): separate outer gap above windows, below the bar's exclusive
  zone. Useful with a bar whose exclusive zone is taller than its
  visible surface (e.g. notch-aware bars), where a negative value
  makes the visible top gap match the side/bottom outer gaps. The
  fullscreen inset tracks the same delta, so a fullscreen window can
  sit flush under the bar surface with no wallpaper band between
  bar and window (at the cost of overlapping the notch's reserved
  rows by the delta; the housing itself is shorter than the reserved
  rows). Pointer input also passes through the notch strip to the
  bar beneath it, so bar widgets remain clickable in fullscreen
  after hovering to reveal them.
- Related config tip (not in the patch): the GNOME polkit
  authentication dialog is a normal toplevel and stacks *below*
  fullscreen windows, becoming hidden and unclickable. Keep it
  reachable with a window rule in your Mango config:
  `window_rule=app_id:^polkit-gnome-authentication-agent-1$,is_overlay:1`

There is no Mango plugin API for compositor behavior (DMS shell plugins
are widgets only), so this ships as a patch plus an auto-rebuild hook.

## Install (Arch-based, mangowm from the repos)

```sh
sudo pacman -S meson ninja base-devel   # if missing
./install.sh
```

`install.sh` installs `update.sh`, the patch, and an ALPM hook to system
locations, then builds the patched Mango for your installed `mangowm`
version and puts it at `/usr/local/bin/mango` (which precedes
`/usr/bin/mango` in the display-manager session PATH). Log out and back
in. A commit-hash suffix in `mango -v` (instead of `release`) confirms
the patched build is active.

Alternatively build the metapackage from this directory with
`makepkg -si`, then run `/usr/local/lib/mango-notch/update.sh` once.

## Updates

`95-mango-notch.hook` (post-transaction, in `/etc/pacman.d/hooks/`)
reruns the build whenever `mangowm` is installed/upgraded: it checks
out the matching upstream tag, reapplies the patch, rebuilds, and
replaces `/usr/local/bin/mango`. If a future upstream change breaks the
patch, the script keeps the previous patched binary, logs to
`/var/log/mango-notch-update.log`, and exits successfully so the pacman
transaction is unaffected — port the patch in `mango-fullscreen-notch.patch`
then and rerun the script manually.

Note: because `/usr/local/bin/mango` shadows the package binary, stock
Mango updates only take effect after the hook rebuilds. That rebuild is
the point of the hook, but it means a failed patch-port leaves you on
the older patched version until fixed.

## Uninstall

```sh
./uninstall.sh
```

Removes the hook, script, and shadow binary; the stock `/usr/bin/mango`
takes over at next login.

## Files

- `mango-fullscreen-notch.patch` — the Mango patch
- `update.sh` — fetch tag → apply patch → build → install (fail-soft)
- `95-mango-notch.hook` — ALPM hook triggering `update.sh`
- `install.sh` / `uninstall.sh` — setup/teardown
- `PKGBUILD` — optional Arch metapackage bundling the above

Source cache lives in `/var/cache/mango-notch/`; the patched binary in
`/usr/local/bin/mango`; state logs in `/var/log/mango-notch-update.log`.
