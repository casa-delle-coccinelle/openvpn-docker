# openvpn-docker

Bare-bones [OpenVPN](https://openvpn.net/) server image, built from the
official upstream release tarball on a minimal Alpine base and pinned to an
exact OpenVPN version.

## What is in the image

- the `openvpn` binary, compiled from the pinned release tarball
- `iptables`, for the NAT masquerade rule the manifests apply
- busybox `sh`, from the Alpine base

Nothing else: no easy-rsa, no plugins, no bundled configuration, no
entrypoint. The deployment mounts the server config, certificates and
client-specific directories, and runs:

```sh
exec openvpn --config /etc/openvpn/setup/openvpn.conf
```

## Image tags

Published to `ghcr.io/casa-delle-coccinelle/openvpn` by
[.github/workflows/build.yaml](.github/workflows/build.yaml) on every push
to `master`:

- `2.7.10` — the pinned OpenVPN version (from `ARG OPENVPN_VERSION` in the
  Dockerfile)
- `latest` — whatever the current `master` builds

## Version updates

Renovate ([.github/workflows/renovate.yaml](.github/workflows/renovate.yaml),
daily) watches OpenVPN GitHub releases and opens a PR bumping
`ARG OPENVPN_VERSION` in the Dockerfile. Patch releases auto-merge; minor
and major bumps wait for a human. The Alpine base image is tracked by
Renovate's built-in Dockerfile manager as well.

The build workflow also builds every PR, so a version bump is compiled and
checked before it can merge.

## Building locally

```sh
podman build --tag openvpn-min .
podman run --rm openvpn-min openvpn --version
```