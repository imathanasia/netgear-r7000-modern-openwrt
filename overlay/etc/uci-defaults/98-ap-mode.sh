#!/bin/sh
uci -q set system.@system[0].hostname='r7000'

uci -q set network.lan.proto='static'
uci -q set network.lan.ipaddr='192.168.1.1'
uci -q set network.lan.netmask='255.255.255.0'
uci -q delete network.lan.gateway
uci -q delete network.lan.dns

uci -q set network.wan.proto='dhcp'

uci -q set dhcp.lan.ignore='0'
uci -q set dhcp.lan.start='100'
uci -q set dhcp.lan.limit='150'
uci -q set dhcp.lan.leasetime='12h'
uci -q delete dhcp.lan.dhcp_option

uci -q delete dhcp.@dnsmasq[0].server
uci -q add_list dhcp.@dnsmasq[0].server='127.0.0.1#5353'
uci -q add_list dhcp.@dnsmasq[0].server='9.9.9.9'
uci -q set dhcp.@dnsmasq[0].noresolv='1'

uci commit network
uci commit dhcp
