#!/bin/sh
set -e

HEADSCALE_URL="${HEADSCALE_URL:-}"
TS_AUTHKEY="${TS_AUTHKEY:-}"
TS_STATE_DIR="${TS_STATE_DIR:-/var/lib/tailscale}"
TS_SOCKET="${TS_SOCKET:-/run/tailscale/tailscaled.sock}"
TS_EXTRA_ARGS="${TS_EXTRA_ARGS:-}"

if [ -z "$HEADSCALE_URL" ] || [ -z "$TS_AUTHKEY" ]; then
  echo "Error: HEADSCALE_URL and TS_AUTHKEY environment variables are required."
  exit 1
fi

mkdir -p "$TS_STATE_DIR" /run/tailscale /dev/net
if [ ! -c /dev/net/tun ]; then
  mknod /dev/net/tun c 10 200 2>/dev/null || true
fi

sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || true
sysctl -w net.ipv6.conf.all.forwarding=1 >/dev/null 2>&1 || true

tailscaled --tun=userspace-networking --state="${TS_STATE_DIR}/tailscaled.state" --socket="${TS_SOCKET}" &
TS_PID=$!

sleep 2

tailscale --socket="${TS_SOCKET}" up \
  --login-server="${HEADSCALE_URL}" \
  --authkey="${TS_AUTHKEY}" \
  --advertise-exit-node \
  --accept-dns=false \
  --force-reauth \
  ${TS_EXTRA_ARGS}

tailscale --socket="${TS_SOCKET}" status

wait "$TS_PID"
