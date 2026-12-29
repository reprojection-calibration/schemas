#!/bin/bash

set -eoux pipefail

apt-get update
apt-get install --no-install-recommends --yes \
    protobuf-compiler \
    shellcheck \
    sqlite3

rm --force --recursive /var/lib/apt/lists/*
