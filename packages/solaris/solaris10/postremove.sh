#!/bin/sh
# postremove script for anveshak-agent
# Anveshak, Inc 2015

if getent passwd anveshak > /dev/null 2>&1; then
  userdel anveshak
fi

if getent group anveshak > /dev/null 2>&1; then
  groupdel anveshak
fi
