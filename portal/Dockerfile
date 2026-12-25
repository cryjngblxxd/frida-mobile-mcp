FROM debian:bookworm-slim

ARG FRIDA_VERSION=17.26.2
ARG FRIDA_PORTAL_SHA256=59054eece6a4bd4717e31fd7f50dde4744dc3412ed669f63b8dd213c3d700945

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL "https://github.com/frida/frida/releases/download/${FRIDA_VERSION}/frida-portal-${FRIDA_VERSION}-linux-x86_64.xz" -o /tmp/frida-portal.xz \
    && echo "${FRIDA_PORTAL_SHA256}  /tmp/frida-portal.xz" | sha256sum -c - \
    && xz -d /tmp/frida-portal.xz \
    && install -m 0755 /tmp/frida-portal /usr/local/bin/frida-portal \
    && rm /tmp/frida-portal

COPY entrypoint.sh /usr/local/bin/portal-entrypoint
RUN chmod 0755 /usr/local/bin/portal-entrypoint

ENV PORTAL_CLUSTER_PORT=27052 \
    PORTAL_CONTROL_PORT=27042

EXPOSE 27052 27042
ENTRYPOINT ["/usr/local/bin/portal-entrypoint"]
