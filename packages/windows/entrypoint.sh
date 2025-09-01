#! /bin/bash

set -ex

JOBS=$1
DEBUG=$2
ZIP_NAME=$3
TRUST_VERIFICATION=$4
CA_NAME=$5

# Compile the anveshak agent for Windows
FLAGS="-j ${JOBS} IMAGE_TRUST_CHECKS=${TRUST_VERIFICATION} CA_NAME=\"${CA_NAME}\" "

if [[ "${DEBUG}" = "yes" ]]; then
    FLAGS+="DEBUG=1 "
fi

if [ -z "${BRANCH}"]; then
    mkdir /anveshak-local-src
    cp -r /local-src/* /anveshak-local-src
else
    URL_REPO=https://github.com/anveshak/anveshak/archive/${BRANCH}.zip

    # Download the anveshak repository
    wget -O anveshak.zip ${URL_REPO} && unzip anveshak.zip
fi

bash -c "make -C /anveshak-*/src deps TARGET=winagent ${FLAGS}"
bash -c "make -C /anveshak-*/src TARGET=winagent ${FLAGS}"

rm -rf /anveshak-*/src/external

zip -r /shared/${ZIP_NAME} /anveshak-*
