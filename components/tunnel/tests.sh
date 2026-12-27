# Tests of the tunnel command, with a fake ssh that keeps "open" in the control
# socket of a running tunnel.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the fake ssh

test_tunnel_is_installed_once() {
  fake uname 'echo Linux'
  check "install succeeds" install_components_by_name tunnel
  check "second install succeeds" install_components_by_name tunnel
  check_equal "it follows the checkout" "$SANDBOX_HOME/.config/dev-env/components/tunnel/tunnel.sh" \
    "$(readlink "$SANDBOX_HOME/.local/bin/tunnel")"
  check "the command runs" in_sandbox "$SANDBOX_HOME/.local/bin/tunnel" list
}

test_another_tunnel_command_is_kept() {
  fake uname 'echo Linux'
  mkdir -p "$SANDBOX_HOME/.local/bin"
  echo mine > "$SANDBOX_HOME/.local/bin/tunnel"
  check "install fails" is_refused install_components_by_name tunnel
  check "the file is kept" grep -qx mine "$SANDBOX_HOME/.local/bin/tunnel"
}

test_tunnels_are_started_listed_and_stopped() {
  fake_ssh
  check "start succeeds" tunnel start web example 8080 80
  check "it forwards the ports" grep -q -- "-L 127.0.0.1:8080:localhost:80 -- example" "$CALLS"
  check "the sockets are private" [ -n "$(find "$SANDBOX_HOME/.ssh/tunnels" -perm 700)" ]
  check "start without a remote port succeeds" tunnel start db example 5432
  check "it uses the same port" grep -q -- "-L 127.0.0.1:5432:localhost:5432 " "$CALLS"
  check_equal "active tunnels" "db 127.0.0.1:5432 web 127.0.0.1:8080" "$(tunnel list | xargs)"
  check "stop succeeds" tunnel stop web
  check_equal "remaining tunnels" "db 127.0.0.1:5432" "$(tunnel list)"
}

test_active_name_is_refused() {
  fake_ssh
  check "start succeeds" tunnel start web example 8080
  check "same name on another port is refused" is_refused tunnel start web example 9090
}

test_stop_closes_every_tunnel_with_the_name() {
  fake_ssh
  check "start succeeds" tunnel start web example 8080
  echo open > "$SANDBOX_HOME/.ssh/tunnels/web.9090.sock"
  check "stop succeeds" tunnel stop web
  check_equal "active tunnels" "" "$(tunnel list)"
}

test_failed_forward_is_reported() {
  fake ssh 'exit 255'
  check_equal "error" "Could not start tunnel web" "$(tunnel start web example 8080 2>&1)"
}

test_stale_sockets_are_cleaned_up() {
  fake_ssh
  mkdir -p "$SANDBOX_HOME/.ssh/tunnels"
  touch "$SANDBOX_HOME/.ssh/tunnels/web.8080.sock"
  check_equal "active tunnels" "" "$(tunnel list)"
  check "the socket is removed" [ ! -e "$SANDBOX_HOME/.ssh/tunnels/web.8080.sock" ]
}

test_stopping_an_unknown_tunnel_fails() {
  fake_ssh
  check "start succeeds" tunnel start oauth example 8080
  check "stop fails" is_refused tunnel stop oatuh
  check_equal "error" "No active tunnel named oatuh" "$(tunnel stop oatuh 2>&1 >/dev/null)"
}

test_invalid_tunnel_arguments_are_refused() {
  fake_ssh
  check "name outside the folder" is_refused tunnel start ../web example 8080
  check "name too long for a socket" is_refused tunnel start "$(printf '%0100d' 0)" example 8080
  check "port that is not a number" is_refused tunnel start web example http
  check "port out of range" is_refused tunnel start web example 65536
  check "missing port" is_refused tunnel start web example
  check "nothing is started" has_no_call "^ssh .*-L"
}

fake_ssh() {
  fake ssh '
    arguments="$*"
    while [ "$1" != -S ]; do shift; done
    case "$arguments" in
      *"-O check"*) grep -qx open "$2" ;;
      *"-O exit"*) rm "$2" ;;
      *) echo open > "$2" ;;
    esac'
}

tunnel() { in_sandbox "$BASH" "$ROOT/components/tunnel/tunnel.sh" "$@"; }
