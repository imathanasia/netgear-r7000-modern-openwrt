# v4 candidate features — research notes

**Status: partly shipped.** Everything marked ✅ is in the v1.0.1 release; the rest is the shortlist for future builds. Install-at-runtime instructions are in [optional-packages.md](optional-packages.md).

## Candidate features awaiting inclusion

1. **VHT80 on 5 GHz** — The `b43-next` driver currently refuses VHT80; VHT40 on adjacent blocks (36+40 and 44+48) works. Radar detection (DFS) requires a 60-second CAC before the AP appears. Runtime tests on the reference unit confirm VHT40 on channels 36+40 and 44+48 is stable; 80 MHz is not attempted.

2. **160 MHz** — Not attempted; the `b43-next` port has no 160 MHz support for BCM4360.

3. **MU-MIMO** — Not implemented by `b43-next` on this hardware.

4. **Beamforming** — Not implemented; relies on driver-level CSI feedback which is absent.

5. **WPA3-PSK** — Not validated on `b43-next`; WPA2-PSK (`psk2`) is the tested and working mode.

6. **Concurrent AP on both bands with full speed** — Tested and working: both APs up simultaneously carry traffic with WPA2-CCMP in hardware. Long-term stability and DFS were not tested.

7. **Hardware offload / FA** — Broadcom flow acceleration (FA) is submitted to `net-next`; without it, routing stays CPU-bound (~600 Mbit/s ceiling). FA would improve NAT/throughput for users with gigabit lines.

8. **LDPC and A-MSDU reception** — Already implemented in `b43-next`; measured improvements in throughput and reliability.

9. **2.4 GHz 40 MHz** — Works but is antisocial in dense areas; HT20 is the seeded default.

10. **Concurrent AP + SQM + AdGuard** — All three run simultaneously on 256 MB RAM; AdGuard’s default filter lists plus query logs can grow; prune or move them to avoid OOM.

11. **wl blob translation** — The `northstar-broadcom-revival` approach packages FreshTomato’s `wl_apsta.o` blob on a stock OpenWrt 25.12 kernel 6.12 via a translation layer (sk_buff shadow, symbol interposition, struct offset shadowing). Tested on Buffalo WZR-1750DHP (BCM4708A0 + BCM4331+BCM4360). All other chipsets listed are untested and may require additional NVRAM/board configuration. A matching blob is required; the recipe: (1) Get the blob (FreshTomota `wl_apsta.o`), (2) Interpose (list symbols the blob imports, compare against target kernel exports, `--redefine-sym` the ones whose ABI moved, use `Makefile.standalone` template), (3) Measure the shadowed structs (build the kernel’s `asm-offsets` trick against the blob’s `config_base` to recover the offset it baked in, and diff against the running kernel’s; machinery at `github.com/umair-gititall/northstar-broadcom-revival`). Only two things actually move for non-Northstar boards: the `wl_apsta.o` and its config_base, still interpose the imports and shadow the skb, still seed NVRAM and drive the tools.

12. ** No 160 MHz, no MU-MIMO, no beamforming: those are not implemented by b43-next on this hardware.**

13. ** Only the two seeded profiles are automated: 2.4 GHz HT20 and 5 GHz VHT80. Other combinations can be set in LuCI, but are less tested.**

14. ** DFS channels need a 60-second CAC before the AP appears.**

15. ** WPA2-PSK (`psk2`) is what the seeded config uses. WPA3 is not validated.**

