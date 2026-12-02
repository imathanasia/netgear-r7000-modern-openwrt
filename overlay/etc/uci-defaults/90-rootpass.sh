#!/bin/sh
HASH='$6$r7000admin$jH6MN8mGCvj84Ge3aiBtr.p/Ymwf.5LhHfMTw1PZU4CyiQm/IdWjhKJNmaykejFULpbA3SmKlBJ68Jnf7YFLu/'

if [ -f /etc/shadow ]; then
	sed -i "s|^root:[^:]*:|root:${HASH}:|" /etc/shadow
fi
exit 0
