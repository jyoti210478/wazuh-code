#!/bin/sh
# preremove script for anveshak-agent
# Anveshak, Inc 2015

control_binary="anveshak-control"

if [ ! -f /var/ossec/bin/${control_binary} ]; then
  control_binary="ossec-control"
fi

/var/ossec/bin/${control_binary} stop
