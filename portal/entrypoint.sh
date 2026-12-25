#!/bin/sh
set -eu

: "${PORTAL_CLUSTER_TOKEN:?Set a strong PORTAL_CLUSTER_TOKEN}"
: "${PORTAL_CONTROL_TOKEN:?Set a strong PORTAL_CONTROL_TOKEN}"
: "${PORTAL_TLS_CERT_PEM:?Set PORTAL_TLS_CERT_PEM to the PEM certificate and private key for Portal TLS}"
: "${PORTAL_CLUSTER_PORT:=27052}"
: "${PORTAL_CONTROL_PORT:=27042}"

umask 077
printf '%s\n' "$PORTAL_TLS_CERT_PEM" > /tmp/portal-tls.pem
# The server certificate/key stays in this container. Extract the public certificate separately for Gadget.config.
unset PORTAL_TLS_CERT_PEM
exec /usr/local/bin/frida-portal \
  --cluster-endpoint="0.0.0.0:${PORTAL_CLUSTER_PORT}" \
  --cluster-certificate=/tmp/portal-tls.pem \
  --cluster-token="$PORTAL_CLUSTER_TOKEN" \
  --control-endpoint="0.0.0.0:${PORTAL_CONTROL_PORT}" \
  --control-certificate=/tmp/portal-tls.pem \
  --control-token="$PORTAL_CONTROL_TOKEN"
