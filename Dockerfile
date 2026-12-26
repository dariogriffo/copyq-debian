# Compiled in Debian 13 (trixie): the oldest suite with Qt >= 6.5 and KDE
# Frameworks 6, which CopyQ needs to use only Qt's public ABI (its Wayland
# clipboard then comes from KGuiAddons). trixie, forky, sid, questing,
# resolute and stonking take the same binaries; bookworm, jammy and noble
# (Qt 6.2/6.4, no KF6) can't.
FROM debian:trixie

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential devscripts equivs ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Build-Depends straight from debian/control, so both build paths match
COPY debian/control /deps/debian/control
RUN apt-get update \
    && cd /deps && mk-build-deps -i -r -t "apt-get -y --no-install-recommends" debian/control \
    && rm -rf /deps /var/lib/apt/lists/*

ARG COPYQ_SRC
COPY ${COPYQ_SRC} /build/copyq
COPY debian /build/copyq/debian

ARG FULL_VERSION
ARG copyq_VERSION
ARG BUILD_OPTS
WORKDIR /build/copyq
RUN printf 'copyq (%s) stable; urgency=medium\n\n  * New upstream release %s.\n\n -- Dario Griffo <dariogriffo@gmail.com>  %s\n' \
        "$FULL_VERSION" "$copyq_VERSION" "$(date -R)" > debian/changelog \
    && dpkg-buildpackage $BUILD_OPTS -us -uc \
    && mkdir /out && mv /build/*.deb /out/
