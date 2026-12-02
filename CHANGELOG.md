# Changelog

## 1.5 — 2026-12-02

RT-AC3200-style v1.5 posture, built and release-tested offline.

- Router mode by default: LAN `192.168.1.1/24`, DHCP on, WAN DHCP, DNS via AdGuard Home
  (`127.0.0.1#5353`, fallback `9.9.9.9`), no LAN gateway/DNS.
- Wi-Fi on by default: both BCM4360 AC-PHY radios through `kmod-b43-next`, `R7000-2G` ch1 HT20
  and `R7000-5G` ch36 VHT80; `wifi-radio off` silences them.
- Credentials: root `r7000-admin`, baked AdGuard admin hash; both changed by the operator after
  flashing.
- Project page: `/router.html` + `/cgi-bin/router-status` shows the live model, radios, interfaces,
  storage and QR; LuCI *Services → ★ Router project* with the correct R7000 repo links.
- Build fixes that make the image boot and work: bcm47xxpart ML-writable patch, `kmod-b43-next`
  in the R7000 device packages, LuCI footer badge, ucode dispatcher, exec bits on all first-boot
  and CGI scripts, soft-float AdGuard, single-pass `.chk` + initramfs build.
- Docs/README/page refreshed to match the shipped defaults; README links the v1.5 release.

## 1.0.1 — 2026-11-16

Router page and release refresh; same firmware base as 1.0.0.

- Removed the unverified claim that the stock updater needs `Expect:` stripped; the recovery
  card now points at `docs/install.md`.
- Added a **Project docs** card to the router page (README, install, recovery, use cases,
  services).
- Rebuilt and re-verified on hardware: `.chk` `eccad30d…`, `-initramfs.trx` `b5532d34…`;
  page audit reports the badge present, no other-board branding, no MAC text, gates off.
- README/asset refresh from the same build: hero, badges, collage, social preview.

## 1.0.0 — 2026-11-16

Initial public release for the Netgear R7000.

Image

- OpenWrt 25.12 (`r0-25058cf`) on Linux 6.18.60, b43-ac-phy base.
- b43-next AC-PHY driver on both BCM4360 radios; VHT80 and DFS.
- Full 122 MB UBI reclaimed into one `rootfs_data` volume (87.6 MB `/overlay`)
  via the bcm47xxpart ML-writable patch.
- Radios off on first boot; `wifi-radio on|off|status`.
- Default LAN `192.168.1.28/24`, DHCP server off, root `changeme`.
- Router project LuCI page and footer badge.
- Optional AdGuard Home / Tailscale gates so neither starts uninvited.

Included

- Flashable `-squashfs.chk` and a matching `-initramfs.trx` for TFTP netboot.
- Package manifest and `SHA256SUMS`.
- Importable `.config` plus the minimal diffconfig.
- Patches for bcm53xx, the R7000 image definition and the LuCI badge.
- Provenance-pinned `package/kernel/b43-next`.
- Docs: install, recovery, firmware layout, Wi-Fi, services, build,
  limitations, discoveries; 16 screenshots.

Fixed during bring-up (kept here as release notes)

- AdGuard Home no longer auto-starts from the image's rc.d: the build
  auto-enables every init script, so `97-adguard-off.sh` now gates it, exactly
  like Wi-Fi and Tailscale.
- LuCI page no longer points at a `/root/backups` directory that a fresh image
  does not contain; it now points at `mtd0`/`mtd1` backup instructions.
- Neutral footer badge id (`router-badge`), no board-specific DOM ids in the
  rendered page.
- Comment/branding cleanup in the shared overlay so R7000 images name the
  correct hardware.
- `speed-down` capped at 64 MiB and gated off unless a test flag exists.
