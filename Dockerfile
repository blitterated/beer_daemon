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

# Build: build tarball file name, no version
FROM build_${TARGETARCH} as build_no_ver
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}.tar.xz"

# Build: build tarball file name with version
FROM build_${TARGETARCH} as build_has_ver
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch-${S6_OL_VERSION}.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}-${S6_OL_VERSION}.tar.xz"

# Build: download and install s6 tarball(s)
FROM build_${S6_OL_TARBALL_V_FLAG} as build_tarball
ARG S6_OL_VERSION
ARG S6_OL_DOWNLOAD_URL="https://github.com/just-containers/s6-overlay/releases/download/v${S6_OL_VERSION}"

WORKDIR /tmp

ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_NOARCH_TARBALL} /tmp
ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_ARCH_TARBALL} /tmp

RUN <<EOT bash
  tar -C / -Jxpf /tmp/${S6_OL_NOARCH_TARBALL}
  tar -C / -Jxpf /tmp/${S6_OL_ARCH_TARBALL}
EOT

RUN <<EOT bash
  rm ${S6_OL_NOARCH_TARBALL}
  rm ${S6_OL_ARCH_TARBALL}
EOT

WORKDIR /root

# Build: services.d service config for version 2
FROM build_tarball as build_svcsd_v2


# Build: services.d service config for version 3 (legacy)
FROM build_tarball as build_svcsd_v3


# Build: s6-rc.d service config for version 3
FROM build_tarball as build_s6rcd_v3

COPY s6-rc.d/type /etc/s6-overlay/s6-rc.d/beer/type
COPY s6-rc.d/run /etc/s6-overlay/s6-rc.d/beer/run
COPY s6-rc.d/finish /etc/s6-overlay/s6-rc.d/beer/finish
COPY s6-rc.d/beer /etc/s6-overlay/s6-rc.d/user/contents.d/beer
COPY beer.sh /opt/beer/beer.sh

RUN <<EOT bash
  chmod +x /etc/s6-overlay/s6-rc.d/beer/run
  chmod +x /etc/s6-overlay/s6-rc.d/beer/finish
EOT

# Build: root build
FROM build_${S6_OL_SUPERVISION}_v${S6_OL_MAJOR_VERSION} as build_final

ENV BOTTLES=20

ENTRYPOINT ["/init"]
