FROM ubuntu as build_base

#ARG S6_OL_VERSION=3.0.0.2
ARG S6_OL_VERSION
ARG S6_OL_TARBALL_V_FLAG

ARG S6_OL_DOWNLOAD_URL="https://github.com/just-containers/s6-overlay/releases/download/v${S6_OL_VERSION}"

RUN apt update && apt --yes upgrade && \
    apt install --yes tar xz-utils

WORKDIR /tmp

FROM build_base as build_amd64
ONBUILD ARG S6_OL_ARCH="x86_64"

FROM build_base as build_arm64
ONBUILD ARG S6_OL_ARCH="aarch64"

FROM build_${TARGETARCH} as build_post_3.1
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}.tar.xz"

FROM build_${TARGETARCH} as build_pre_3.1
ONBUILD ARG S6_OL_NOARCH_TARBALL="s6-overlay-noarch-${S6_OL_VERSION}.tar.xz"
ONBUILD ARG S6_OL_ARCH_TARBALL="s6-overlay-${S6_OL_ARCH}-${S6_OL_VERSION}.tar.xz"

FROM build_${S6_OL_TARBALL_V_FLAG} as build_final

ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_NOARCH_TARBALL} /tmp
RUN tar -C / -Jxpf /tmp/${S6_OL_NOARCH_TARBALL}
ADD ${S6_OL_DOWNLOAD_URL}/${S6_OL_ARCH_TARBALL} /tmp
RUN tar -C / -Jxpf /tmp/${S6_OL_ARCH_TARBALL}

WORKDIR /root

COPY s6-rc.d/type /etc/s6-overlay/s6-rc.d/beer/type
COPY s6-rc.d/run /etc/s6-overlay/s6-rc.d/beer/run
COPY s6-rc.d/finish /etc/s6-overlay/s6-rc.d/beer/finish
COPY s6-rc.d/beer /etc/s6-overlay/s6-rc.d/user/contents.d/beer
COPY beer.sh /opt/beer/beer.sh

ENV BOTTLES=20

ENTRYPOINT ["/init"]
