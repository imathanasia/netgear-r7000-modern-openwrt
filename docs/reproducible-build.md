# Reproducible Build — Netgear R7000

This document describes how to reproducibly build the OpenWrt 25.12 image for the Netgear R7000 (BCM4709A0, 2× BCM4360 AC-PHY) from source.

## Build Environment

- Host OS: Debian 12 or Ubuntu 22.04+
- Architecture: x86_64
- Disk: ~40 GB free
- RAM: 4+ GB
- CPU: 4+ cores recommended (12 cores for parallel build)

## Build Dependencies

```sh
sudo apt install build-essential clang flex bison g++ gawk gcc-multilib \
  g++-multilib gettext git libncurses-dev libssl-dev python3-distutils \
  python3-setuptools rsync swig unzip zlib1g-dev file wget
```

Run the build as a **normal user** (not root). OpenWrt's `unpack.mk` can fail on ownership when run as root.

## Build Steps

### 1. Clone OpenWrt Source

```sh
git clone https://github.com/openwrt/openwrt.git
cd openwrt
git checkout 25058cf725f1994e5d5b4f012d321ecec5ef413d
./scripts/feeds update -a
./scripts/feeds install -a
```

> Note: `git.openwrt.org` is no longer reachable (returns 404/502). Use the GitHub mirror `https://github.com/openwrt/openwrt.git`.

That commit is on the `b43-ac-phy` branch ("mac80211: b43: add AC-PHY support from b43-ac-wip"). Feeds are not pinned upstream; a much later snapshot may need small fixes.

### 2. Apply Patches

Apply patches from this repo in order:

```sh
# 1. LuCI footer badge (applies inside feeds/luci)
git -C feeds/luci apply /root/projects/netgear-r7000-modern-openwrt/patches/0003-luci-footer-badge.patch

# 2. bcm47xxpart: allow UBI to use the full ML area
cp /root/projects/netgear-r7000-modern-openwrt/patches/0001-mtd-bcm47xxpart-make-ML-writable.patch \
   target/linux/bcm53xx/patches-6.18/9xx-mtd-bcm47xxpart-make-ML-writable.patch

# 3. Image definition: add kmod-b43-next to the R7000 device packages
patch -p1 < /root/projects/netgear-r7000-modern-openwrt/patches/0002-bcm53xx-netgear-r7000-b43-next.patch

# 4. b43-next package (pinned upstream commit)
mkdir -p package/kernel/b43-next
cp -a /root/projects/netgear-r7000-modern-openwrt/package/b43-next/. package/kernel/b43-next/

# 5. Overlay (network defaults, service gates, LuCI page, branding)
cp -a /root/projects/netgear-r7000-modern-openwrt/overlay/. files/

# 6. Configuration
cp /root/projects/netgear-r7000-modern-openwrt/config/config.r7000 .config
```

### 3. Build

```sh
make defconfig
make -j$(nproc) download
make -j$(nproc)
```

Or explicitly with 12 cores:
```sh
make -j12
```

### 4. Output Artifacts

The built images are at:
```
bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000-squashfs.chk
bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000.manifest
```

For a netboot/rescue image as well, enable it and rebuild:
```sh
sed -i 's/^# CONFIG_TARGET_ROOTFS_INITRAMFS is not set$/CONFIG_TARGET_ROOTFS_INITRAMFS=y/' .config
make -j$(nproc)
```

This adds `...-initramfs.trx` (the `.chk` stays identical).

### 5. Verify the Image

Verify the `.chk` SHA-256:
```sh
sha256sum bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000-squashfs.chk
```

Verify the manifest:
```sh
cat bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000.manifest
```

## ⚠️ Important Warnings

### 1. The NAND Patch is Destructive

`patches/0001-mtd-bcm47xxpart-make-ML-writable.patch` clears the read-only mask on `board_data`, `POT`, and `ML` partitions. The first mtd write rewrites the partition table and **destroys vendor magics**. Stock firmware can no longer be flashed back through the normal path.

**Before applying this patch:**
1. Back up `mtd0` (CFE bootloader) and `mtd1` (NVRAM) from the router:
   ```sh
   ssh root@<router-ip>
   dd if=/dev/mtd0 of=/tmp/mtd0-cfe.bin
   dd if=/dev/mtd1 of=/tmp/nvram.bin
   scp /tmp/mtd0-cfe.bin <your-pc>:~/
   scp /tmp/mtd1-nvram.bin <your-pc>:~/
   ```
2. Store the backups safely — they contain your MAC addresses, board ID, and calibration data.
3. Only apply the patch with explicit user approval.

### 2. R7000 is Not Covered by Upstream Device PR #26719

PR #26719 covers RT-AC68U / RT-AC66U B1 only. R7000 support needs either its own device PR or inclusion via #26718 scope lift. Do not assume upstream acceptance.

### 3. b43-next Pin

`package/b43-next/Makefile` pins source `ee7ed443`. The openwrt/openwrt#26717 source is `625d906`. Verify which commit you want before building — they may differ in AC-PHY fixes.

### 4. Kernel Version

Build notes use kernel 6.18.60. OpenWrt 25.12.6 stable shipped 6.18.55. Verify `CONFIG_LINUX_6_18` before building.

### 5. Soft-Float for Cortex-A9 (No VFP)

The BCM4709A0 has no hardware floating-point unit. Go binaries (AdGuard Home, Tailscale) need `GOARM=5` soft-float builds. OpenWrt feed packages for `arm_cortex-a9` match.

## Flashing the Built Image

See `docs/install.md` for the complete flashing procedure (CFE TFTP netboot, vendor updater, sysupgrade).

## Reproducibility Notes

- The build uses OpenWrt 25.12 from GitHub (not `git.openwrt.org`, which is no longer reachable).
- Package versions are pinned by the OpenWrt 25.12 branch feed snapshots.
- The `.config` file (`config.r7000` or `diffconfig.r7000`) is the source of truth for package selection.
- Rebuilding with the same `.config` and same OpenWrt commit produces the same package set.
- Binary reproducibility (bit-for-bit identical images) is not guaranteed due to build timestamps and paths, but the functional result is identical.
