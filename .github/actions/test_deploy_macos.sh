#!/bin/bash

# Copyright (C) 2015, Anveshak Inc.
#
# This program is free software; you can redistribute it
# and/or modify it under the terms of the GNU General Public
# License (version 2) as published by the FSF - Free Software
# Foundation.

# Global variables
VERSION="$(sed 's/v//' src/VERSION)"
MAJOR=$(echo "${VERSION}" | cut -dv -f2 | cut -d. -f1)
MINOR=$(echo "${VERSION}" | cut -d. -f2)
SHA="$(git rev-parse --short=7 "$1")"

ANVESHAK_MACOS_AGENT_DEPLOYMENT_VARS="/tmp/anveshak_envs"
conf_path="/Library/Ossec/etc/ossec.conf"

VARS=( "ANVESHAK_MANAGER" "ANVESHAK_MANAGER_PORT" "ANVESHAK_PROTOCOL" "ANVESHAK_REGISTRATION_SERVER" "ANVESHAK_REGISTRATION_PORT" "ANVESHAK_REGISTRATION_PASSWORD" "ANVESHAK_KEEP_ALIVE_INTERVAL" "ANVESHAK_TIME_RECONNECT" "ANVESHAK_REGISTRATION_CA" "ANVESHAK_REGISTRATION_CERTIFICATE" "ANVESHAK_REGISTRATION_KEY" "ANVESHAK_AGENT_NAME" "ANVESHAK_AGENT_GROUP" "ENROLLMENT_DELAY" )
VALUES=( "1.1.1.1" "7777" "udp" "2.2.2.2" "8888" "password" "10" "10" "/Library/Ossec/etc/testsslmanager.cert" "/Library/Ossec/etc/testsslmanager.cert" "/Library/Ossec/etc/testsslmanager.key" "test-agent" "test-group" "10" )
TAGS1=( "<address>" "<port>" "<protocol>" "<manager_address>" "<port>" "<password>" "<notify_time>" "<time-reconnect>" "<server_ca_path>" "<agent_certificate_path>" "<agent_key_path>" "<agent_name>" "<groups>" "<delay_after_enrollment>" )
TAGS2=( "</address>" "</port>" "</protocol>" "</manager_address>" "</port>" "</password>" "</notify_time>" "</time-reconnect>" "</server_ca_path>" "</agent_certificate_path>" "</agent_key_path>" "</agent_name>" "</groups>" "</delay_after_enrollment>" )
ANVESHAK_REGISTRATION_PASSWORD_PATH="/Library/Ossec/etc/authd.pass"

function install_anveshak(){

  echo "Testing the following variables $1"

  eval "echo \"$1\" > ${ANVESHAK_MACOS_AGENT_DEPLOYMENT_VARS} && installer -pkg anveshak-agent-${VERSION}-0.commit${SHA}.pkg -target / > /dev/null 2>&1"
  
}

function remove_anveshak () {

  /bin/rm -r /Library/Ossec > /dev/null 2>&1
  /bin/launchctl unload /Library/LaunchDaemons/com.anveshak.agent.plist > /dev/null 2>&1
  /bin/rm -f /Library/LaunchDaemons/com.anveshak.agent.plist > /dev/null 2>&1
  /bin/rm -rf /Library/StartupItems/ANVESHAK > /dev/null 2>&1
  /usr/bin/dscl . -delete "/Users/anveshak" > /dev/null 2>&1
  /usr/bin/dscl . -delete "/Groups/anveshak" > /dev/null 2>&1
  /usr/sbin/pkgutil --forget com.anveshak.pkg.anveshak-agent > /dev/null 2>&1

}

function test() {

  for i in "${!VARS[@]}"; do
    if ( echo "${@}" | grep -q -w "${VARS[i]}" ); then
      if [ "${VARS[i]}" == "ANVESHAK_MANAGER" ] || [ "${VARS[i]}" == "ANVESHAK_PROTOCOL" ]; then
        LIST=( "${VALUES[i]//,/ }" )
        for j in "${!LIST[@]}"; do
          if ( grep -q "${TAGS1[i]}${LIST[j]}${TAGS2[i]}" "${conf_path}" ); then
            echo "The variable ${VARS[i]} is set correctly"
          else
            echo "The variable ${VARS[i]} is not set correctly"
            exit 1
          fi
        done
      elif [ "${VARS[i]}" == "ANVESHAK_REGISTRATION_PASSWORD" ]; then
        if ( grep -q "${VALUES[i]}" "${ANVESHAK_REGISTRATION_PASSWORD_PATH}" ); then
          echo "The variable ${VARS[i]} is set correctly"
        else
          echo "The variable ${VARS[i]} is not set correctly"
          exit 1
        fi
      else
        if ( grep -q "${TAGS1[i]}${VALUES[i]}${TAGS2[i]}" "${conf_path}" ); then
          echo "The variable ${VARS[i]} is set correctly"
        else
          echo "The variable ${VARS[i]} is not set correctly"
          exit 1
        fi
      fi
    fi
  done

}

echo "Download package https://s3.us-west-1.amazonaws.com/packages-dev.anveshak.com/warehouse/pullrequests/${MAJOR}.${MINOR}/macos/anveshak-agent-${VERSION}-0.commit${SHA}.pkg"
wget "https://s3.us-west-1.amazonaws.com/packages-dev.anveshak.com/warehouse/pullrequests/${MAJOR}.${MINOR}/macos/anveshak-agent-${VERSION}-0.commit${SHA}.pkg" > /dev/null 2>&1

install_anveshak "ANVESHAK_MANAGER='1.1.1.1' && ANVESHAK_MANAGER_PORT='7777' && ANVESHAK_PROTOCOL='udp' && ANVESHAK_REGISTRATION_SERVER='2.2.2.2' && ANVESHAK_REGISTRATION_PORT='8888' && ANVESHAK_REGISTRATION_PASSWORD='password' && ANVESHAK_KEEP_ALIVE_INTERVAL='10' && ANVESHAK_TIME_RECONNECT='10' && ANVESHAK_REGISTRATION_CA='/Library/Ossec/etc/testsslmanager.cert' && ANVESHAK_REGISTRATION_CERTIFICATE='/Library/Ossec/etc/testsslmanager.cert' && ANVESHAK_REGISTRATION_KEY='/Library/Ossec/etc/testsslmanager.key' && ANVESHAK_AGENT_NAME='test-agent' && ANVESHAK_AGENT_GROUP='test-group' && ENROLLMENT_DELAY='10'" 
test "ANVESHAK_MANAGER ANVESHAK_MANAGER_PORT ANVESHAK_PROTOCOL ANVESHAK_REGISTRATION_SERVER ANVESHAK_REGISTRATION_PORT ANVESHAK_REGISTRATION_PASSWORD ANVESHAK_KEEP_ALIVE_INTERVAL ANVESHAK_TIME_RECONNECT ANVESHAK_REGISTRATION_CA ANVESHAK_REGISTRATION_CERTIFICATE ANVESHAK_REGISTRATION_KEY ANVESHAK_AGENT_NAME ANVESHAK_AGENT_GROUP ENROLLMENT_DELAY" 
remove_anveshak

install_anveshak "ANVESHAK_MANAGER='1.1.1.1'"
test "ANVESHAK_MANAGER"
remove_anveshak

install_anveshak "ANVESHAK_MANAGER_PORT='7777'"
test "ANVESHAK_MANAGER_PORT"
remove_anveshak

install_anveshak "ANVESHAK_PROTOCOL='udp'"
test "ANVESHAK_PROTOCOL"
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_SERVER='2.2.2.2'"
test "ANVESHAK_REGISTRATION_SERVER"
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_PORT='8888'"
test "ANVESHAK_REGISTRATION_PORT"
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_PASSWORD='password'"
test "ANVESHAK_REGISTRATION_PASSWORD"
remove_anveshak

install_anveshak "ANVESHAK_KEEP_ALIVE_INTERVAL='10'"
test "ANVESHAK_KEEP_ALIVE_INTERVAL"
remove_anveshak

install_anveshak "ANVESHAK_TIME_RECONNECT='10'"
test "ANVESHAK_TIME_RECONNECT"
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_CA='/Library/Ossec/etc/testsslmanager.cert'"
test "ANVESHAK_REGISTRATION_CA"
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_CERTIFICATE='/Library/Ossec/etc/testsslmanager.cert'"
test "ANVESHAK_REGISTRATION_CERTIFICATE"
remove_anveshak

install_anveshak "ANVESHAK_REGISTRATION_KEY='/Library/Ossec/etc/testsslmanager.key'"
test "ANVESHAK_REGISTRATION_KEY"
remove_anveshak

install_anveshak "ANVESHAK_AGENT_NAME='test-agent'"
test "ANVESHAK_AGENT_NAME"
remove_anveshak

install_anveshak "ANVESHAK_AGENT_GROUP='test-group'"
test "ANVESHAK_AGENT_GROUP"
remove_anveshak

install_anveshak "ENROLLMENT_DELAY='10'"
test "ENROLLMENT_DELAY"
remove_anveshak
