# Build

## Host

Debian/Ubuntu x86_64, ~40 GB free, 4+ GB RAM. Install the standard OpenWrt
build dependencies:

```sh
sudo apt install build-essential clang flex bison g++ gawk gcc-multilib \
  g++-multilib gettext git libncurses-dev libssl-dev python3-distutils \
  python3-setuptools rsync swig unzip zlib1g-dev file wget
```

Prefer building as a normal user. If building as root on this container, apply
`patches/0001-unpack-no-same-owner.patch` to `include/unpack.mk` before
`make defconfig` (or the build will fail on foreign-owned tarball entries with
`Cannot change ownership ... Invalid argument`). The patch is checked into this
project and must be applied idempotently by the build script.

## Base tree

```sh
git clone https://github.com/openwrt/openwrt.git
cd openwrt
git checkout 25058cf725f1994e5d5b4f012d321ecec5ef413d
./scripts/feeds update -a
./scripts/feeds install -a
```
> Link check 2026-11-29: `git.openwrt.org/openwrt/openwrt.git` returned 404; the GitHub mirror returned 200. Use the GitHub URL above.

That commit is on the `b43-ac-phy` branch:
"mac80211: b43: add AC-PHY support from b43-ac-wip". Feeds are not pinned
upstream; a much later snapshot may need small fixes.

## ⚠️ Important warnings (read before building)

1. **`patches/0001-mtd-bcm47xxpart-make-ML-writable.patch` is destructive.** It clears the
   read-only mask on `board_data`, `POT` and `ML`. The first mtd write rewrites the
   partition table and destroys the vendor magics/layout — stock firmware can no
   longer be flashed back through the normal path without a full restore. Back up
   `mtd0` (CFE) and `mtd1` (nvram) before the first flash, and only apply this with
   explicit user approval.
2. **The R7000 is not covered by upstream device PR #26719** (that is RT-AC68U /
   RT-AC66U B1). R7000 support needs either its own device PR or inclusion via
   #26718 scope lift. Do not assume upstream acceptance.
3. **`b43-next` pin:** `package/b43-next/Makefile` pins source `ee7ed443` while the
   openwrt/openwrt#26717 source is `625d906` (2026-11-20). Verify which commit you
   want before building; the two may differ in AC-PHY fixes.
4. Kernel 6.18 (build notes use 6.18.60). OpenWrt 25.12.6 stable shipped 6.18.55 —
   verify `CONFIG_LINUX_6_18` before building.


That commit is on the `b43-ac-phy` branch:
"mac80211: b43: add AC-PHY support from b43-ac-wip". Feeds are not pinned
upstream; a much later snapshot may need small fixes.

## Apply this repo

```sh
# 1. LuCI footer badge (applies inside feeds/luci)
git -C feeds/luci apply /path/to/repo/patches/0003-luci-footer-badge.patch

# 2. bcm47xxpart: allow UBI to use the full ML area
cp /path/to/repo/patches/0001-mtd-bcm47xxpart-make-ML-writable.patch \
   target/linux/bcm53xx/patches-6.18/9xx-mtd-bcm47xxpart-make-ML-writable.patch

# 3. image definition: add kmod-b43-next to the R7000 device packages
patch -p1 < /path/to/repo/patches/0002-bcm53xx-netgear-r7000-b43-next.patch

# 4. b43-next package (pinned upstream commit)
mkdir -p package/kernel/b43-next
cp -a /path/to/repo/package/b43-next/. package/kernel/b43-next/

# 5. overlay (network defaults, service gates, LuCI page, branding)
cp -a /path/to/repo/overlay/. files/

# 6. configuration
cp /path/to/repo/config/config.r7000 .config
```

`config/diffconfig.r7000` is the minimal delta over the target defaults; use
`cp config/diffconfig.r7000 .config && make defconfig` if you prefer a smaller
file over `config/config.r7000`.

## Build

```sh
make defconfig
make -j"$(nproc)" download
make -j"$(nproc)"
```

Outputs:

```
bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000-squashfs.chk
bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r7000.manifest
```

For a netboot/rescue image as well, enable it and rebuild:

```sh
sed -i 's/^# CONFIG_TARGET_ROOTFS_INITRAMFS is not set$/CONFIG_TARGET_ROOTFS_INITRAMFS=y/' .config
make -j"$(nproc)"       # adds ...-initramfs.trx (the .chk stays identical)
```

## Reproducibility notes

- The kernel, `b43-next` commit and the base tree are pinned; feeds are not.
- `b43-next` is pinned at `ee7ed443dc8dde43bd2b2e9aea7d170ad5e92e1b`
  (GPL-2.0-only) and squashes firmware `6.30.163.46` (784.2) to core rev 42 /
  AC.
- The image build enables every `rc.common` init script (`prepare_rootfs` in
  `include/rootfs.mk`). Optional services must therefore disable themselves in
  `/etc/uci-defaults` on first boot — that is what `95-wifi-off.sh`,
  `96-tailscale-off.sh` and `97-adguard-off.sh` do.
- If you change the overlay's init scripts, also clear stale
  `etc/rc.d` entries from `build_dir/target-*/rootfs-cache-*/root` and
  `build_dir/target-*/root-bcm53xx`; the staging cache otherwise keeps
  symlinks created by an earlier build.
