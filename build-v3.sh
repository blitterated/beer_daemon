#!/bin/bash

#set -x

source build-common.sh

#S6_OL_VERSION=3.0.0.2
#S6_OL_VERSION=3.1.0.0
S6_OL_VERSION=3.1.6.0
S6_OL_SUPERVISION=s6rcd
S6_OL_MAJOR_VERSION="$(get_s6_major_version)"
S6_OL_TARBALL_V_FLAG="$(get_s6_version_flag)"

check_config_values

log_vars

build_image "beer-v3"
