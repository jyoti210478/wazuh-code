#!/bin/sh
# uninstall script for anveshak-agent
# Anveshak, Inc 2015

control_binary="anveshak-control"

if [ ! -f /var/ossec/bin/${control_binary} ]; then
  control_binary="ossec-control"
fi

## Stop and remove application
/var/ossec/bin/${control_binary} stop
rm -rf /var/ossec/

## stop and unload dispatcher
#/bin/launchctl unload /Library/LaunchDaemons/com.anveshak.agent.plist

# remove launchdaemons
rm -f /etc/init.d/anveshak-agent
rm -rf /etc/rc2.d/S97anveshak-agent
rm -rf /etc/rc3.d/S97anveshak-agent

## Remove User and Groups
userdel anveshak 2> /dev/null
groupdel anveshak 2> /dev/null

exit 0
