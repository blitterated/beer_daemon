# include for build scripts

check_config_values () {
  check_tarballs_by_version || exit 1
  check_supervision_by_version || exit 1
}

check_tarballs_by_version () {
  if [[ "$S6_OL_VERSION" == "3.0.0.0" ]] || \
     [[ "$S6_OL_VERSION" == "3.1.0.2-1" ]]; then
    echo "s6-overlay version ${S6_OL_VERSION} does not have installation tarballs available."
    exit 1
  fi
}

check_supervision_by_version () {
  if [[ "$S6_OL_MAJOR_VERSION" == "2" ]] && \
     [[ "$S6_OL_SUPERVISION" == "s6rcd" ]]; then
    echo "s6-rc.d supervision is not available in s6-overlay version 2."
    exit 1
  fi
}

get_s6_major_version () {
  echo "${S6_OL_VERSION%%.*}"
}

get_s6_version_flag () {
  if [[ "$S6_OL_VERSION" < "3.1.0.0" ]] && \
     [[ "$S6_OL_VERSION" > "2.9.9.9" ]]; then
    echo "has_ver"
  else
    echo "no_ver"
  fi
}

log_vars () {
  echo "version: ${S6_OL_VERSION}"
  echo "majversion: ${S6_OL_MAJOR_VERSION}"
  echo "supervision: ${S6_OL_SUPERVISION}"
  echo "tarball: ${S6_OL_TARBALL_V_FLAG}"
}

build_image () {
  IMAGE_NAME="$1"

  docker build \
    --build-arg S6_OL_VERSION="${S6_OL_VERSION}" \
    --build-arg S6_OL_SUPERVISION="${S6_OL_SUPERVISION}" \
    --build-arg S6_OL_MAJOR_VERSION="${S6_OL_MAJOR_VERSION}" \
    --build-arg S6_OL_TARBALL_V_FLAG="${S6_OL_TARBALL_V_FLAG}" \
    --progress=plain \
    -t "${IMAGE_NAME}" .
}
