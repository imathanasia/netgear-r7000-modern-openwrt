#!/bin/sh
if [ ! -f /etc/router-wifi.conf ]; then
cat > /etc/router-wifi.conf <<'EOC'
SSID="R7000"
KEY="r7000-change-me-now"
COUNTRY="PL"
CH_2G="1"
CH_5G="36"
HTMODE_5G="VHT80"
EOC
fi

n=0
while [ "$n" -lt 60 ]; do
	[ -n "$(uci -q show wireless 2>/dev/null | sed -n 's/^wireless\.\([^.]*\)=wifi-device$/\1/p')" ] && break
	sleep 2
	n=$((n + 1))
done

for dev in $(uci -q show wireless 2>/dev/null | sed -n 's/^wireless\.\([^.]*\)=wifi-device$/\1/p'); do
	band=$(uci -q get "wireless.$dev.band")
	uci -q set "wireless.$dev.disabled=0"
	uci -q set "wireless.$dev.country=PL"
	case "$band" in
	2g)
		uci -q set "wireless.$dev.channel=1"
		uci -q set "wireless.$dev.htmode=HT20"
		;;
	*)
		uci -q set "wireless.$dev.channel=36"
		uci -q set "wireless.$dev.htmode=VHT80"
		;;
	esac
done

for ifc in $(uci -q show wireless 2>/dev/null | sed -n 's/^wireless\.\([^.]*\)=wifi-iface$/\1/p'); do
	dev=$(uci -q get "wireless.$ifc.device")
	band=$(uci -q get "wireless.$dev.band")
	case "$band" in
	2g) ssid=R7000-2G ;;
	*)  ssid=R7000-5G ;;
	esac
	uci -q set "wireless.$ifc.disabled=0"
	uci -q set "wireless.$ifc.ssid=$ssid"
	uci -q set "wireless.$ifc.encryption=psk2"
	uci -q set "wireless.$ifc.key=r7000-change-me-now"
done

uci -q commit wireless
/etc/init.d/router-wifi enable 2>/dev/null
wifi up 2>/dev/null
exit 0
