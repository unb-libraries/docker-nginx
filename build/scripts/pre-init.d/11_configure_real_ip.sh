#!/usr/bin/env sh
set -eu

# Restore the client address when nginx runs behind a reverse proxy.
#
# NGINX_REAL_IP_FROM lists the proxies nginx trusts: addresses or CIDR ranges,
# separated by spaces or commas. For a connection from one of them, nginx takes
# the client address from the NGINX_REAL_IP_HEADER request header (the last
# address in it), and uses that address in $remote_addr, the access and error
# logs, allow/deny rules and the REMOTE_ADDR passed to FastCGI.
#
# An empty NGINX_REAL_IP_FROM leaves nginx using the connection's address.
#
# List only proxies that append the address they received the connection from
# to the header. A listed address that forwards the header unchanged lets any
# client choose its own address.

REAL_IP_CONF_FILE="$NGINX_CONFD_DIR/daemon/real-ip.conf"
REAL_IP_HEADER="${NGINX_REAL_IP_HEADER:-X-Forwarded-For}"
REAL_IP_SOURCES=$(printf '%s' "${NGINX_REAL_IP_FROM:-}" | tr ',' ' ')

rm -f "$REAL_IP_CONF_FILE"

# Unquoted on purpose: split the list on whitespace.
# shellcheck disable=SC2086
set -- $REAL_IP_SOURCES
if [ "$#" -eq 0 ]; then
  exit 0
fi

case "$REAL_IP_HEADER" in
  *[!A-Za-z0-9_-]*|'')
    echo "[real-ip] ERROR: NGINX_REAL_IP_HEADER '$REAL_IP_HEADER' is not a header name." >&2
    exit 1
    ;;
esac

mkdir -p "$(dirname "$REAL_IP_CONF_FILE")"
{
  echo "# Written by $(basename "$0") from NGINX_REAL_IP_FROM and NGINX_REAL_IP_HEADER."
  for SOURCE in "$@"; do
    case "$SOURCE" in
      *[!0-9A-Fa-f.:/]*)
        echo "[real-ip] ERROR: '$SOURCE' in NGINX_REAL_IP_FROM is not an address or CIDR range." >&2
        exit 1
        ;;
    esac
    echo "set_real_ip_from $SOURCE;"
  done
  echo "real_ip_header $REAL_IP_HEADER;"
} > "$REAL_IP_CONF_FILE"

echo "[real-ip] Trusting $REAL_IP_HEADER from: $*"
