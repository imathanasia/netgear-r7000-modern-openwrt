# Release artifacts — v1.5

Compiled from OpenWrt 25.12 (b43-ac-phy tree @ `25058cf`), target bcm53xx/generic,
device netgear_r7000.

- `…-squashfs.chk` — flashable image (Netgear board ID `U12H270T00_NETGEAR`).
- `…-initramfs.trx` — CFE TFTP netboot image (rename to `vmlinuz` on the TFTP server).
- `…-manifest` — exact package set (includes `kmod-b43-next` and AdGuard Home).
- `SHA256SUMS` — verify with `sha256sum -c SHA256SUMS`.

Defaults: LAN `192.168.1.1/24`, DHCP on, WAN DHCP, root `r7000-admin`, both AC-PHY
radios on (`R7000-2G` ch1 HT20, `R7000-5G` ch36 VHT80), DNS via AdGuard Home
`127.0.0.1#5353`. Tailscale stays opt-in via `/opt/tailscale`.

See the root `README.md`, `CHANGELOG.md`, and `docs/` for build, install, recovery,
and feature notes.
