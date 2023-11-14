# syntax=docker/dockerfile:1

ARG S6_OL_VERSION
ARG S6_OL_VERSION
ARG S6_OL_MAJOR_VERSION
ARG S6_OL_TARBALL_V_FLAG
ARG S6_OL_SUPERVISION

FROM ubuntu as build_base
RUN apt update && apt --yes upgrade && \
    apt install --yes tar xz-utils

FROM build_base as build_amd64
ONBUILD ARG S6_OL_ARCH="x86_64"

FROM build_base as build_arm64
ONBUILD ARG S6_OL_ARCH="aarch64"

FROM build_${TARGETARCH} as build_post_3.1
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}.tar.xz"

FROM build_${TARGETARCH} as build_pre_3.1
ARG S6_OL_VERSION
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch-${S6_OL_VERSION}.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}-${S6_OL_VERSION}.tar.xz"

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

# delete tarballs in /tmp
RUN <<EOT bash
  rm ${S6_OL_NOARCH_TARBALL}
  rm ${S6_OL_ARCH_TARBALL}
EOT

WORKDIR /root

FROM build_tarball as build_s6rcd

COPY s6-rc.d/type /etc/s6-overlay/s6-rc.d/beer/type
COPY s6-rc.d/run /etc/s6-overlay/s6-rc.d/beer/run
COPY s6-rc.d/finish /etc/s6-overlay/s6-rc.d/beer/finish
COPY s6-rc.d/beer /etc/s6-overlay/s6-rc.d/user/contents.d/beer
COPY beer.sh /opt/beer/beer.sh

FROM build_${S6_OL_SUPERVISION} as build_final

ENV BOTTLES=20

ENTRYPOINT ["/init"]
