#!/usr/bin/env bash
# Starts, lists and stops named SSH port forwards that run in the background.
# Each one has its own control socket, named after the tunnel and its local
# port. The sockets are the only record of what is running, and commands sent
# through them can't reach other SSH sessions.
# Must stay compatible with bash 3.2, the version macOS ships.
set -euo pipefail
shopt -s nullglob

SOCKETS_FOLDER="$HOME/.ssh/tunnels"
# macOS allows 103 bytes, and ssh adds 17 while it creates the socket.
MAX_SOCKET_PATH_LENGTH=86

main() {
  case "${1:-}:$#" in
    start:4 | start:5) start_tunnel "$2" "$3" "$4" "${5:-$4}" ;;
    list:1) list_tunnels ;;
    stop:2) stop_tunnel "$2" ;;
    *) fail "$(usage)" ;;
  esac
}

start_tunnel() {
  local name="$1" host="$2" local_port="$3" remote_port="$4"
  local socket="$SOCKETS_FOLDER/$name.$local_port.sock"
  require_valid_name "$name"
  require_valid_port "$local_port"
  require_valid_port "$remote_port"
  require_short_path "$socket"
  remove_stale_sockets
  if has_tunnel "$name"; then
    fail "Tunnel $name is already active"
  fi

  create_private_folder
  open_tunnel "$socket" "$host" "127.0.0.1:$local_port:localhost:$remote_port" ||
    fail "Could not start tunnel $name"
  echo "Tunnel $name started on 127.0.0.1:$local_port"
}

require_valid_name() {
  case "$1" in
    "" | -* | *[!A-Za-z0-9_-]*) fail "Invalid name: '$1'. Use letters, digits, - and _" ;;
  esac
}

require_valid_port() { is_port "$1" || fail "Invalid port: '$1'"; }

is_port() {
  case "$1" in
    "" | 0* | *[!0-9]* | ??????*) return 1 ;;
  esac
  [ "$1" -le 65535 ]
}

require_short_path() {
  local LC_ALL=C # counts bytes, not characters
  [ "${#1}" -le "$MAX_SOCKET_PATH_LENGTH" ] || fail "Name too long for a socket path: $1"
}

remove_stale_sockets() {
  local socket
  for socket in "$SOCKETS_FOLDER"/*.sock; do
    is_active "$socket" || rm -f "$socket"
  done
}

is_active() { send_control_command check "$1"; }

# ssh wants a host here but doesn't use it, so the user's settings don't matter.
send_control_command() { ssh -F /dev/null -S "$2" -O "$1" tunnel 2>/dev/null; }

has_tunnel() { [ -n "$(echo "$SOCKETS_FOLDER/$1".*.sock)" ]; }

create_private_folder() {
  (umask 077 && mkdir -p "$SOCKETS_FOLDER")
  chmod 700 "$SOCKETS_FOLDER"
}

# The user's settings could close an idle tunnel (ControlPersist) or drop its
# forward without an error (ClearAllForwardings).
open_tunnel() {
  local socket="$1" host="$2" forward="$3"
  ssh -fN -M -S "$socket" -o ControlPersist=no -o ClearAllForwardings=no \
    -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 \
    -L "$forward" -- "$host"
}

list_tunnels() {
  local socket name_and_port
  remove_stale_sockets
  for socket in "$SOCKETS_FOLDER"/*.sock; do
    name_and_port="$(basename "$socket" .sock)"
    echo "${name_and_port%.*} 127.0.0.1:${name_and_port##*.}"
  done
}

stop_tunnel() {
  local name="$1" socket
  require_valid_name "$name"
  remove_stale_sockets
  has_tunnel "$name" || fail "No active tunnel named $name"

  # Two starts at the same moment can both get the name.
  for socket in "$SOCKETS_FOLDER/$name".*.sock; do
    close_tunnel "$socket" || fail "Could not stop tunnel $name"
  done
  echo "Tunnel $name stopped"
}

close_tunnel() {
  send_control_command exit "$1" && wait_until_closed "$1" && rm -f "$1"
}

# ssh acknowledges the request before it exits and frees the port.
wait_until_closed() {
  for _ in {1..50}; do
    is_active "$1" || return 0
    sleep 0.1
  done
  return 1
}

usage() {
  cat <<'USAGE'
Usage:
  tunnel start <name> <host> <local_port> [remote_port]
  tunnel list
  tunnel stop <name>
USAGE
}

fail() {
  echo "$*" >&2
  exit 1
}

main "$@"
