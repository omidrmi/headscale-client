FROM alpine:3.24

RUN apk add --no-cache ca-certificates iptables ip6tables curl tar

ARG TARGETARCH
RUN set -e && \
    case "${TARGETARCH:-amd64}" in \
      amd64) TS_ARCH="amd64" ;; \
      arm64) TS_ARCH="arm64" ;; \
      *) TS_ARCH="amd64" ;; \
    esac && \
    mkdir -p /tmp/ts /usr/local/bin && \
    curl -fsSL "https://pkgs.tailscale.com/stable/tailscale_latest_${TS_ARCH}.tgz" -o /tmp/ts/ts.tgz && \
    tar -xzf /tmp/ts/ts.tgz -C /tmp/ts --strip-components=1 && \
    mv /tmp/ts/tailscale /tmp/ts/tailscaled /usr/local/bin/ && \
    chmod +x /usr/local/bin/tailscale /usr/local/bin/tailscaled && \
    rm -rf /tmp/ts

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
