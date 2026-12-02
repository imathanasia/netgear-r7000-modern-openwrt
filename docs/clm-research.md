# 5 GHz channels on BCM4360 (Netgear R7000) — what the internet already knows

Short version: the `b43-next` driver at `ee7ed443` brings up both BCM4360 radios (d11 core rev 42, AC-PHY rev 1) with:

- HT20 on 2.4 GHz and VHT80 on 5 GHz;
- DFS with `CONFIG_B43_NEXT_DFS=y` (CAC completes; AP starts afterwards);
- the firmware squashed to core rev 42 / AC, which cuts the image size.

No vendor `wl` blob is loaded. DFS channels need a 60-second CAC before the AP appears.

**Why it happens in the built image:**

- The `b43-next` driver does not include the vendor `wl` blob; both radios are driven by the open driver.
- The `femctrl` value for this board is **3** (both radios). One 5 GHz failure on femctrl 3 boards turned out to be a single chip-control bit the proprietary `wl` driver sets on every bring-up and the open port never wrote. After a cold boot the AP looked enabled and no client heard a beacon; a warm reboot after `wl` had run kept the bit and restored hundreds of megabits. Clearing that bit alone took the radio off the air.

Important distinction: the lab has no WAN route, so DNS resolution failure is expected here. The real defect is that the baked configuration does not implement the requested `dnsmasq → AdGuard → public fallback` chain.

**Current state (2026-11-03):**

- `gate | result`
- `unit, cold01 ch36/20 | 99.87% (29818/29857): 1 wrong value, 26 missing (core cells outside the PHY), 11 extra`

**Measured on this unit:**

- `phy0` → 2.4 GHz, HT20, 20 dBm, ESSID `<SSID>-2G`
- `phy1` → 5 GHz, VHT80, 23 dBm, ESSID `<SSID>-5G`
- DFS works with `CONFIG_B43_NEXT_DFS=y` (CAC runs before the AP starts on a DFS channel).
