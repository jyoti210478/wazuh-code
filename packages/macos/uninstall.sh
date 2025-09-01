#!/bin/sh

## Stop and remove application
sudo /Library/Ossec/bin/anveshak-control stop
sudo /bin/rm -r /Library/Ossec*

# remove launchdaemons
/bin/rm -f /Library/LaunchDaemons/com.anveshak.agent.plist

## remove StartupItems
/bin/rm -rf /Library/StartupItems/ANVESHAK

## Remove User and Groups
/usr/bin/dscl . -delete "/Users/anveshak"
/usr/bin/dscl . -delete "/Groups/anveshak"

/usr/sbin/pkgutil --forget com.anveshak.pkg.anveshak-agent
/usr/sbin/pkgutil --forget com.anveshak.pkg.anveshak-agent-etc

# In case it was installed via Puppet pkgdmg provider

if [ -e /var/db/.puppet_pkgdmg_installed_anveshak-agent ]; then
    rm -f /var/db/.puppet_pkgdmg_installed_anveshak-agent
fi

echo
echo "Anveshak agent correctly removed from the system."
echo

exit 0
