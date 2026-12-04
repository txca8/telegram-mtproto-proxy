
#!/bin/sh
set -eu

: "${DATA_DIR:=/data}"
: "${PUBLIC_PORT:=443}"
: "${STATS_PORT:=8888}"
: "${WORKERS:=1}"

mkdir -p "$DATA_DIR"

SECRET_FILE="$DATA_DIR/proxy-secret-user"

# Generate or load persistent client secret
if [ -n "${PROXY_SECRET:-}" ]; then
    SECRET="$PROXY_SECRET"
    printf '%s\n' "$SECRET" > "$SECRET_FILE"
elif [ -s "$SECRET_FILE" ]; then
    SECRET="$(tr -d '\r\n ' < "$SECRET_FILE")"
else
    SECRET="$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')"
    printf '%s\n' "$SECRET" > "$SECRET_FILE"
fi

if ! printf '%s' "$SECRET" | grep -Eq '^[0-9a-fA-F]{32}$'; then
    echo "ERROR: Invalid PROXY_SECRET: expected 32 hexadecimal characters" >&2
    exit 1
fi

# Validate Telegram sponsored proxy tag
if [ -n "${PROXY_TAG:-}" ] && ! printf '%s' "$PROXY_TAG" | grep -Eq '^[0-9a-fA-F]{32}$'; then
    echo "ERROR: Invalid PROXY_TAG: expected 32 hexadecimal characters from @MTProxybot" >&2
    exit 1
fi

# Download official Telegram proxy configuration
curl --fail --silent --show-error --location \
    https://core.telegram.org/getProxySecret \
    --output "$DATA_DIR/proxy-secret"

curl --fail --silent --show-error --location \
    https://core.telegram.org/getProxyConfig \
    --output "$DATA_DIR/proxy-multi.conf"

chmod 0644 "$DATA_DIR/proxy-secret"
chmod 0644 "$DATA_DIR/proxy-multi.conf"
chmod 0600 "$SECRET_FILE"

# Build startup command
set -- /usr/local/bin/mtproto-proxy \
    -u nobody \
    -p "$STATS_PORT" \
    -H "$PUBLIC_PORT" \
    -S "$SECRET" \
    --aes-pwd "$DATA_DIR/proxy-secret" \
    -M "$WORKERS"

# Add sponsored proxy tag when configured
if [ -n "${PROXY_TAG:-}" ]; then
    set -- "$@" -P "$PROXY_TAG"
fi

set -- "$@" "$DATA_DIR/proxy-multi.conf"

echo "Starting DAKI MTProto Proxy..."
echo "Public TCP port: $PUBLIC_PORT"

exec "$@"
