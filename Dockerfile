# Bare-bones OpenVPN image.
#
# Builds OpenVPN from the upstream source tarball pinned to OPENVPN_VERSION
# (kept current by Renovate, see renovate.json) on a minimal Alpine base.
# The result contains nothing but the openvpn binary plus the small helpers
# the Kubernetes manifests rely on around it: busybox sh (from the Alpine
# base) and iptables (for the NAT masquerade rule).
#
# The image ships no entrypoint or configuration of its own: the consuming
# deployment mounts the server config, certificates and client-specific
# directories and runs `openvpn --config ...` directly.

FROM alpine:3.25 AS build

ARG OPENVPN_VERSION=2.7.10

RUN apk add --no-cache build-base linux-headers openssl-dev libcap-ng-dev

WORKDIR /src
# Official release tarball (ships the generated ./configure; the GitHub
# auto-generated source archive does not).
RUN wget -O /tmp/openvpn.tar.gz "https://github.com/OpenVPN/openvpn/releases/download/v${OPENVPN_VERSION}/openvpn-${OPENVPN_VERSION}.tar.gz" \
      && tar -xzf /tmp/openvpn.tar.gz --strip-components=1 \
      && test -f configure

# --disable-dco: the kernel data-channel-offload module is not in use, and
# enabling DCO would require libnl at build and runtime.
# --disable-plugins: authentication is certificate-based; the bundled plugins
# (auth-pam, down-root) are unused and auth-pam would pull in libpam.
RUN ./configure --prefix=/usr --disable-lzo --disable-lz4 --disable-dco --disable-plugins \
    && make -j"$(nproc)" \
    && make install-strip DESTDIR=/opt/openvpn

FROM alpine:3.25

# libcrypto3/libssl3 ship in the Alpine base via ssl_client, but the openvpn
# binary links them directly, so declare them explicitly.
RUN apk add --no-cache iptables libcrypto3 libssl3 libcap-ng

COPY --from=build /opt/openvpn/usr/sbin/openvpn /usr/sbin/openvpn