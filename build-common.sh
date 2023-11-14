# include for build scripts

get_s6_major_version () {
  echo "${S6_OL_VERSION%%.*}"
}

get_s6_version_flag () {
  if [[ "$S6_OL_VERSION" < "3.1.0.0" ]]; then
    echo "pre_3.1"
  else
    echo "post_3.1"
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
