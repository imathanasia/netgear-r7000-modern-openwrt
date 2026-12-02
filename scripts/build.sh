#!/bin/sh
# Rebuild the Netgear R7000 OpenWrt image from an existing OpenWrt tree.
# usage: TREE=/path/to/openwrt [CFG=/path/to/config] scripts/build.sh
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TREE=${TREE:-$HERE/../openwrt}
CFG=${CFG:-$HERE/config/diffconfig.r7000}

if [ ! -d "$TREE/.git" ]; then
	echo "OpenWrt tree not found at $TREE" >&2
	exit 1
fi
cd "$TREE"

cp "$CFG" .config
FORCE_UNSAFE_CONFIGURE=1 make defconfig

# Apply patches (must match docs/build.md order)
PATCHES_DIR="$HERE/patches"
if [ -d "$PATCHES_DIR" ]; then
	echo "Applying LuCI footer badge patch..."
	git -C feeds/luci apply "$PATCHES_DIR/0003-luci-footer-badge.patch" 2>/dev/null || echo "Patch already applied or feeds/luci not present"

	echo "Copying mtd-bcm47xxpart ML-writable patch..."
	cp "$PATCHES_DIR/0001-mtd-bcm47xxpart-make-ML-writable.patch" \
	   target/linux/bcm53xx/patches-6.18/9xx-mtd-bcm47xxpart-make-ML-writable.patch

	echo "Applying R7000 b43-next device patch..."
	patch -p1 < "$PATCHES_DIR/0002-bcm53xx-netgear-r7000-b43-next.patch"

	echo "Copying b43-next package..."
	mkdir -p package/kernel/b43-next
	cp -a "$HERE/package/b43-next/." package/kernel/b43-next/

	echo "Copying overlay to files/..."
	cp -a "$HERE/overlay/." files/
fi

echo "Copying config..."
cp "$HERE/config/diffconfig.r7000" .config

echo "Running make defconfig..."
FORCE_UNSAFE_CONFIGURE=1 make defconfig

echo "Building with $(nproc) cores..."
FORCE_UNSAFE_CONFIGURE=1 make -j"$(nproc)"

echo "=== Build artifacts ==="
ls -lh bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000-squashfs.chk 2>/dev/null || echo "No .chk artifact yet (build may still be running or failed)"
ls -lh bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000-initramfs.trx 2>/dev/null || echo "No initramfs artifact yet"
sha256sum bin/targets/bcm53xx/generic/netgear_r7000* 2>/dev/null || true
