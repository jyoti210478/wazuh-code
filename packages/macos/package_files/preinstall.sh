#! /bin/bash
# By Spransy, Derek" <DSPRANS () emory ! edu> and Charlie Scott
# Modified by C3ihub <www.c3ihub.com>.
# This program is a free software; you can redistribute it and/or modify it under the terms of GPLv2

#####
# This checks for an error and exits with a custom message
# Returns zero on success
# $1 is the message
# $2 is the error code

DIR="/Library/Ossec"
ARCH="PACKAGE_ARCH"

function check_errm
{
    if  [[ ${?} != "0" ]]
        then
        echo "${1}";
        exit ${2};
        fi
}

function check_arch
{
    local system_arch=$(uname -m)

    if [ "$ARCH" = "intel64" ] && [ "$system_arch" = "arm64" ]; then
        if ! arch -x86_64 zsh -c '' &> /dev/null; then
            >&2 echo "ERROR: Rosetta is not installed. Please install it and try again."
            exit 1
        fi
    elif [ "$ARCH" = "arm64" ] && [ "$system_arch" = "x86_64" ]; then
        >&2 echo "ERROR: Incompatible architecture. Please use the Intel package on this system."
        exit 1
    fi
}

check_arch

if [ -d "${DIR}" ]; then
    echo "A Anveshak agent installation was found in ${DIR}. Will perform an upgrade."
    upgrade="true"
    touch "${DIR}/ANVESHAK_PKG_UPGRADE"

    if [ -f "${DIR}/ANVESHAK_RESTART" ]; then
        rm -f "${DIR}/ANVESHAK_RESTART"
    fi

    # Stops the agent before upgrading it
    if ${DIR}/bin/anveshak-control status | grep "is running" > /dev/null 2>&1; then
        touch "${DIR}/ANVESHAK_RESTART"
        ${DIR}/bin/anveshak-control stop
        restart="true"
    elif ${DIR}/bin/ossec-control status | grep "is running" > /dev/null 2>&1; then
        touch "${DIR}/ANVESHAK_RESTART"
        ${DIR}/bin/ossec-control stop
        restart="true"
    fi

    echo "Backing up configuration files to ${DIR}/config_files/"
    mkdir -p ${DIR}/config_files/
    cp -r ${DIR}/etc/{ossec.conf,client.keys,local_internal_options.conf,shared} ${DIR}/config_files/

    if [ -d ${DIR}/logs/ossec ]; then
        echo "Renaming ${DIR}/logs/ossec to ${DIR}/logs/anveshak"
        mv ${DIR}/logs/ossec ${DIR}/logs/anveshak
    fi

    if [ -d ${DIR}/queue/ossec ]; then
        echo "Renaming ${DIR}/queue/ossec to ${DIR}/queue/sockets"
        mv ${DIR}/queue/ossec ${DIR}/queue/sockets
    fi

    if pkgutil --pkgs | grep -i anveshak-agent-etc > /dev/null 2>&1 ; then
        echo "Removing previous package receipt for anveshak-agent-etc"
        pkgutil --forget com.anveshak.pkg.anveshak-agent-etc
    fi
fi

DSCL="/usr/bin/dscl";
if [[ ! -f "$DSCL" ]]
    then
    echo "Error: I couldn't find dscl, dying here";
    exit
fi


# get unique id numbers (uid, gid) that are greater than 100
echo "Getting unique id numbers (uid, gid)"
unset -v i new_uid new_gid idvar;
declare -i new_uid=0 new_gid=0 i=100 idvar=0;
while [[ $idvar -eq 0 ]]; do
    i=$[i+1]
    if [[ -z "$(${DSCL} . -search /Users uid ${i})" ]] && [[ -z "$(${DSCL} . -search /Groups gid ${i})" ]];
        then
        echo "Found available UID and GID: $i"
        new_uid=$i
        new_gid=$i
        idvar=1
   fi
done

echo "UID available for anveshak user is:";
echo ${new_uid}

# Verify that the uid and gid exist and match
if [[ $new_uid -eq 0 ]] || [[ $new_gid -eq 0 ]];
    then
    echo "Getting unique id numbers (uid, gid) failed!";
    exit 1;
fi
if [[ ${new_uid} != ${new_gid} ]]
    then
    echo "I failed to find matching free uid and gid!";
    exit 5;
fi

# Creating the group
echo "Checking group..."
if [[ $(dscl . -read /Groups/anveshak) ]]
    then
    echo "anveshak group already exists.";
else
    sudo ${DSCL} localhost -create /Local/Default/Groups/anveshak
    check_errm "Error creating group anveshak" "67"
    sudo ${DSCL} localhost -createprop /Local/Default/Groups/anveshak PrimaryGroupID ${new_gid}
    sudo ${DSCL} localhost -createprop /Local/Default/Groups/anveshak RealName anveshak
    sudo ${DSCL} localhost -createprop /Local/Default/Groups/anveshak RecordName anveshak
    sudo ${DSCL} localhost -createprop /Local/Default/Groups/anveshak RecordType: dsRecTypeStandard:Groups
    sudo ${DSCL} localhost -createprop /Local/Default/Groups/anveshak Password "*"
fi

# Creating the user
echo "Checking user..."
if [[ $(dscl . -read /Users/anveshak) ]]
    then
    echo "anveshak user already exists.";
else
    sudo ${DSCL} localhost -create /Local/Default/Users/anveshak
    check_errm "Error creating user anveshak" "77"
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak RecordName anveshak
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak RealName anveshak
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak UserShell /usr/bin/false
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak NFSHomeDirectory /var/anveshak
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak UniqueID ${new_uid}
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak PrimaryGroupID ${new_gid}
    sudo ${DSCL} localhost -append /Local/Default/Groups/anveshak GroupMembership anveshak
    sudo ${DSCL} localhost -createprop /Local/Default/Users/anveshak Password "*"
fi

#Hide the fixed users
echo "Hiding the fixed anveshak user"
dscl . create /Users/anveshak IsHidden 1
