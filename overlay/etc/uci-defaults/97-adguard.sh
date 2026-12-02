#!/bin/sh
mkdir -p /etc/adguardhome /var/lib/adguardhome
chown -R adguardhome:adguardhome /etc/adguardhome /var/lib/adguardhome 2>/dev/null
chmod 700 /etc/adguardhome
chmod 600 /etc/adguardhome/adguardhome.yaml 2>/dev/null

uci -q set adguardhome.config.config_file=/etc/adguardhome/adguardhome.yaml
uci -q commit adguardhome

/etc/init.d/adguardhome enable 2>/dev/null
/etc/init.d/adguardhome start 2>/dev/null
/etc/init.d/adguard-hl disable 2>/dev/null
/etc/init.d/adguard-hl stop 2>/dev/null
exit 0
