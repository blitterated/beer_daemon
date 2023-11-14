#!/bin/bash

#set -x

#S6_OL_VERSION=3.0.0.2
#S6_OL_VERSION=3.1.0.0
S6_OL_VERSION=3.1.6.0

S6_OL_SUPERVISION=s6rcd
#S6_OL_SUPERVISION=svcsd

S6_OL_MAJOR_VERSION="${S6_OL_VERSION%%.*}"

get_s6_version_flag () {
  if [[ "$S6_OL_VERSION" < "3.1.0.0" ]]; then
    echo "pre_3.1"
  else
    echo "post_3.1"
  fi
}

S6_OL_TARBALL_V_FLAG="$(get_s6_version_flag)"

echo "version: ${S6_OL_VERSION}"
echo "majversion: ${S6_OL_MAJOR_VERSION}"
echo "supervision: ${S6_OL_SUPERVISION}"
echo "tarball: ${S6_OL_TARBALL_V_FLAG}"

docker build \
  --build-arg S6_OL_VERSION="${S6_OL_VERSION}" \
  --build-arg S6_OL_SUPERVISION="${S6_OL_SUPERVISION}" \
  --build-arg S6_OL_MAJOR_VERSION="${S6_OL_MAJOR_VERSION}" \
  --build-arg S6_OL_TARBALL_V_FLAG="${S6_OL_TARBALL_V_FLAG}" \
  --progress=plain \
  -t beer-s6-rc .
