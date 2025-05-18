# syntax=docker/dockerfile:1

ARG S6_OL_VERSION
ARG S6_OL_MAJOR_VERSION
ARG S6_OL_TARBALL_V_FLAG
ARG S6_OL_SUPERVISION

# Build: ubuntu base with updates
FROM ubuntu as build_base
RUN apt update && apt --yes upgrade && \
    apt install --yes tar xz-utils

# Build: specify intel architecture
FROM build_base as build_amd64
ONBUILD ARG S6_OL_ARCH="x86_64"

# Build: specify apple architecture
FROM build_base as build_arm64
ONBUILD ARG S6_OL_ARCH="aarch64"

# The following three FROMs use BUILDARCH which comes for free with BuildKit.
# https://docs.docker.com/engine/reference/builder/#automatic-platform-args-in-the-global-scope

# Build: build tarball file name, no version for version 2
FROM build_${BUILDARCH} as build_no_ver_v2
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}.tar.gz"

# Build: build tarball file name, no version for version 3
FROM build_${BUILDARCH} as build_no_ver_v3
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}.tar.xz"

# Build: build tarball file name with version for version 3
FROM build_${BUILDARCH} as build_has_ver_v3
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch-${S6_OL_VERSION}.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}-${S6_OL_VERSION}.tar.xz"

# Build: download and install s6 tarball(s) for version 2
FROM build_${S6_OL_TARBALL_V_FLAG}_v2 as build_tarball_v2
ARG S6_OL_VERSION
ARG S6_OL_DOWNLOAD_URL="https://github.com/just-containers/s6-overlay/releases/download/v${S6_OL_VERSION}"

WORKDIR /tmp

ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_ARCH_TARBALL} /tmp

RUN <<EOT bash -xe
  # https://github.com/just-containers/s6-overlay/tree/v2.2.0.3#installation
  # For CentOS 7, Ubuntu 20.04, and distros that have /bin as a symlink to /usr/bin
  tar xzf ${S6_OL_ARCH_TARBALL} -C / --exclude="./bin"
  tar xzf ${S6_OL_ARCH_TARBALL} -C /usr ./bin

  rm ${S6_OL_ARCH_TARBALL}
EOT

# Build: download and install s6 tarball(s) for version 3
FROM build_${S6_OL_TARBALL_V_FLAG}_v3 as build_tarball_v3
ARG S6_OL_VERSION
ARG S6_OL_DOWNLOAD_URL="https://github.com/just-containers/s6-overlay/releases/download/v${S6_OL_VERSION}"

WORKDIR /tmp

ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_NOARCH_TARBALL} /tmp
ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_ARCH_TARBALL} /tmp

RUN <<EOT bash -xe
  tar -C / -Jxpf /tmp/${S6_OL_NOARCH_TARBALL}
  tar -C / -Jxpf /tmp/${S6_OL_ARCH_TARBALL}

  rm ${S6_OL_NOARCH_TARBALL}
  rm ${S6_OL_ARCH_TARBALL}
EOT

WORKDIR /root

# Build: services.d service config for version 2
FROM build_tarball_v2 as build_svcsd_v2

COPY services.d/run /etc/services.d/beer/run
COPY services.d/finish /etc/services.d/beer/finish
COPY beer.sh /opt/beer/beer.sh

ENV PATH=$PATH:/opt/beer

# Build: services.d service config for version 3 (legacy)
FROM build_tarball_v3 as build_svcsd_v3

COPY services.d/run /etc/services.d/beer/run
COPY services.d/finish /etc/services.d/beer/finish
COPY beer.sh /opt/beer/beer.sh

RUN <<EOT bash -xe
  chmod +x /etc/services.d/beer/run
  chmod +x /etc/services.d/beer/finish
  sed -i '$ s|$|:/opt/beer/|' /etc/s6-overlay/config/global_path
EOT

# Build: s6-rc.d service config for version 3
FROM build_tarball_v3 as build_s6rcd_v3

COPY s6-rc.d/type /etc/s6-overlay/s6-rc.d/beer/type
COPY s6-rc.d/run /etc/s6-overlay/s6-rc.d/beer/run
COPY s6-rc.d/finish /etc/s6-overlay/s6-rc.d/beer/finish
COPY s6-rc.d/beer /etc/s6-overlay/s6-rc.d/user/contents.d/beer
COPY beer.sh /opt/beer/beer.sh

RUN <<EOT bash -xe
  chmod +x /etc/s6-overlay/s6-rc.d/beer/run
  chmod +x /etc/s6-overlay/s6-rc.d/beer/finish
EOT

# Build: root build
FROM build_${S6_OL_SUPERVISION}_v${S6_OL_MAJOR_VERSION} as build_final

ENV BOTTLES=20

ENTRYPOINT ["/init"]
