# Verified hardware facts

Read from `ubus`, `dmesg`, `/proc/mtd` and `iwinfo` on the running box.

| | |
|---|---|
| SoC | Broadcom **BCM4709A0**, ARMv7 Cortex-A9, 2 cores @ 1 GHz, **no VFP** |
| RAM | 256 MB DDR3 |
| Flash | 128 MB NAND, UBI over the full region: 122 MB → 96.8 MB `rootfs_data` → 87.6 MB `/overlay` |
| Wi-Fi | **2 × BCM4360** (3×3, 2.4 GHz + 5 GHz), d11 rev 42, AC-PHY rev 1 |
| Ethernet | 4 × GbE LAN + 1 × GbE WAN (BCM53010 switch in the SoC) |
| USB | 1 × USB 3.0 (xHCI) + 1 × USB 2.0 |
| Kernel | Linux 6.18.60, `b43-next` (no `wl`, no Broadcom userspace) |
| Default LAN | `192.168.1.1/24`, DHCP server **on** |
| Default login | `root` / `r7000-admin` |

> **Before you connect it to anything:** change the root password, change the Wi-Fi key in `/etc/router-wifi.conf`, and set your own country. The image ships with a placeholder key and the radios **off**.
