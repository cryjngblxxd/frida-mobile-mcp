# Frida Portal on Railway

This directory is a separate Railway Docker service source for the official Frida Portal binary. Set the Railway service root directory to `portal`; do not point the existing `frida-mobile-mcp` service at this directory.

The image downloads the official Frida 17.26.2 Linux x86_64 Portal release and verifies its published SHA-256 before installing it. The matching iOS Gadget asset is `frida-gadget-17.26.2-ios-universal.dylib.xz` (SHA-256 `511a3fdbc97be296a68b71d6e8ef381ddf614291352aa9a4d0a800e49809abce`). Use the same Frida version for Portal, Gadget, and the MCP server's frida-node runtime. The Portal service requires these runtime variables:

- `PORTAL_CLUSTER_TOKEN`: random secret required by the Gadget-to-Portal cluster endpoint.
- `PORTAL_CONTROL_TOKEN`: separate random secret required by the MCP-to-Portal control endpoint.
- `PORTAL_TLS_CERT_PEM`: PEM certificate and private key used by Portal for TLS. Keep this sealed/private.

The container binds both endpoints to `0.0.0.0`: cluster on `PORTAL_CLUSTER_PORT` (default `27052`) and control on `PORTAL_CONTROL_PORT` (default `27042`). Create a TCP proxy only for the cluster port, for Gadget connections from the phone. Keep control on Railway private networking; configure the MCP service's `FRIDA_MCP_REMOTE` with the Portal service's private domain and control port, and configure `FRIDA_MCP_REMOTE_TOKEN`, `FRIDA_MCP_REMOTE_CERT` (public certificate PEM), and `FRIDA_MCP_REMOTE_PLATFORM=ios` there. This changes/redeploys the MCP service and is intentionally not performed by this source change.

Do not create Gadget config until Railway supplies the cluster TCP-proxy endpoint. Do not put `PORTAL_TLS_CERT_PEM` in the IPA; only the public certificate is safe to embed. Extract it with `openssl x509 -in portal-tls.pem -out portal-trust.pem` and pass that file to the Gadget config generator. The cluster token will be embedded in `FridaGadget.config`, so use a dedicated random token and rotate it if the IPA is shared. Pass the token through a protected local file (`--token-file`), not a command-line literal.

ESign must be able to add the Frida dylib to the app and make the app's main executable load it, then re-sign the IPA with a profile valid for the iPhone. The ESign build/version and its injection controls are not determined by this repo, so this source does not claim that an arbitrary ESign install can perform that step. Merely copying the dylib into `Frameworks` does not load it.

After Portal is deployed and returns its TCP proxy endpoint, generate the app config without inventing a host or port:

```sh
frida-mobile-mcp gadget --platform ios --interaction connect \
  --address "$PORTAL_TCP_HOST" --port "$PORTAL_TCP_PORT" \
  --token-file ./portal-cluster-token.txt \
  --certificate-file ./portal-trust.pem --print
```

The host, proxy port, token file, and public certificate file must be populated from the actual deployed Portal service first.

## Local smoke test

```sh
docker build -t frida-portal:17.26.2 .
PORTAL_CLUSTER_TOKEN='local-random-cluster-secret' \
PORTAL_CONTROL_TOKEN='local-random-control-secret' \
PORTAL_TLS_CERT_PEM="$(cat server-and-key.pem)" \
docker run --rm -p 27052:27052 -p 27042:27042 \
  -e PORTAL_CLUSTER_TOKEN -e PORTAL_CONTROL_TOKEN \
  -e PORTAL_TLS_CERT_PEM \
  frida-portal:17.26.2
```

This does not create Railway resources or configure the existing MCP service. Railway deployment requires the service source to be connected and the variables/network settings to be set there.
