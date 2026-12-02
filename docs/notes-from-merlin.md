# What the old Netgear firmware told us

The stock boot log was used as ground truth for the build:

* Linux 2.6 — reason the old firmware is not a safe place to stay
* CPU: Broadcom BCM4709A0, ARMv7 Cortex-A9, 2 cores @ 1 GHz, no VFP
* The vendor `wl` driver is a closed Broadcom blob; no open-source driver existed for this hardware before the b43-next port
* The vendor layout wastes half the NAND (ML region forced read-only by `bcm47xxpart`)
* The stock firmware had no SQM, no AdGuard, no Tailscale, no WireGuard, no mwan3, no ddns-scripts in the base install
* The vendor CFE bootloader always provides a recovery mode; sysupgrade never touches `mtd0` or `mtd1`
* The vendor NVRAM (`mtd1`) carries MACs, board id, `boot_wait`, and calibration data; the patch `0001-mtd-bcm47xxpart-make-ML-writable.patch` clears the read-only mask so the first-boot UBI setup can format the full 122 MB UBI container
