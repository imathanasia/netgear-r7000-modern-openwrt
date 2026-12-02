#!/bin/sh
# flash-ml only mounts an already-created "flash" volume. Tailscale stays
# disabled until it has a node key; 96-tailscale-off is its opt-in gate.
/etc/init.d/flash-ml enable 2>/dev/null
exit 0
