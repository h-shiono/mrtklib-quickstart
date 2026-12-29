#!/usr/bin/env bash
# ============================================================================
#  start-browser.sh  -  container + UI; the receiver is opened by the browser
#
#  Role:
#   1. Check Docker Desktop and the published ports, and look for the receiver.
#   2. docker run the container. No device is passed in: Docker Desktop for Mac
#      cannot pass one, so the browser opens the receiver's serial port (Web
#      Serial API, "Browser serial" in the UI).
#   3. Wait for the UI to answer, then open it in a browser.
#
#  Idempotency: an existing container with the same name is removed first.
# ============================================================================
set -euo pipefail

LIB=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=common.sh
source "$LIB/common.sh"

CONTAINER_PORT=8000
UI_URL="http://localhost:$HOST_PORT"
# Probed by address: the port is published on 127.0.0.1 only, while
# 'localhost' may resolve to ::1 first.
PROBE_URL="http://127.0.0.1:$HOST_PORT"

REPO_ROOT=$(cd "$LIB/../../.." && pwd)
WORKSPACE="$REPO_ROOT/mrtklib-quickstart-data/workspace"
DATA_DIR="$REPO_ROOT/mrtklib-quickstart-data/data"

# As root, docker does not find the user's Docker Desktop, and the data folders
# would belong to root.
if [[ $EUID -eq 0 ]]; then
    fail 'Running as root' "Run start.command without sudo, as your normal user"
fi

# --- 1. Prerequisite checks --------------------------------------------------
step 'Starting prerequisite checks'

# Collected rather than failing one at a time, so one run reports everything.
symptoms=() nexts=()
add_problem() { symptoms+=("$1"); nexts+=("$2"); }

docker_up=0
if check_docker; then
    docker_up=1
    ok 'Docker Desktop is running'
else
    add_problem "$DOCKER_SYMPTOM" "$DOCKER_NEXT"
fi

# Both published ports must be free, or docker run fails outright.
busy=()
for port in "$HOST_PORT" "$OUT_PORT"; do
    if port_in_use "$port"; then busy+=("$port"); fi
done
if ((${#busy[@]} == 0)); then
    ok "Ports $HOST_PORT, $OUT_PORT are free"
elif ((docker_up)) && [[ -n $(docker ps -q --filter "name=^$CONTAINER_NAME\$") ]]; then
    warn "Port(s) ${busy[*]} in use, but an existing '$CONTAINER_NAME' container will be removed at startup"
else
    add_problem "Port(s) ${busy[*]} already in use" \
                "Free the port, or change HOST_PORT / OUT_PORT in lib/common.sh: see docs 90-troubleshooting"
fi

# The receiver is not required to start: its port is only opened later, from
# the browser.
ports=$(receiver_ports) || ports=''   # a failed lookup is no reason to stop
if [[ -n $ports ]]; then
    ok "Receiver serial port(s): ${ports//$'\n'/ }"
else
    warn 'No receiver serial port found. Connect the receiver by USB, and allow the accessory if macOS asks'
fi

if ((${#symptoms[@]} > 0)); then
    printf '\n%s[ERROR] Prerequisite checks failed (%d problem(s))%s\n' "$C_ERR" "${#symptoms[@]}" "$C_OFF"
    for i in "${!symptoms[@]}"; do
        printf '%s  %d. %s%s\n'            "$C_ERR"  "$((i + 1))" "${symptoms[i]}" "$C_OFF"
        printf '%s     Next step: %s%s\n' "$C_WARN" "${nexts[i]}" "$C_OFF"
    done
    echo
    exit 1
fi
ok 'Prerequisite checks passed'

# --- 2. Run the container ----------------------------------------------------
step 'Starting the mrtklib-docker-ui container'

if [[ -n $(docker ps -aq --filter "name=^$CONTAINER_NAME\$") ]]; then
    step "Removing existing container '$CONTAINER_NAME'"
    docker rm -f "$CONTAINER_NAME" >/dev/null
fi

mkdir -p "$WORKSPACE" "$DATA_DIR"

# Pull as its own, visible step: inside docker run it looks like a hang.
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
    step "Downloading the image ($IMAGE); this takes a few minutes the first time"
    docker pull "$IMAGE" || fail 'docker pull failed' 'Check the internet connection and run start.command again'
fi

# The UI is published on this computer only: it has no login unless a token is
# set. OUT_PORT is the solution's TCP output (docs 81-appendix-output).
step "docker run ($IMAGE)"
docker run -d --name "$CONTAINER_NAME" \
    -p "127.0.0.1:$HOST_PORT:$CONTAINER_PORT" \
    -p "$OUT_PORT:$OUT_PORT" \
    -v "$WORKSPACE:/workspace:rw" \
    -v "$DATA_DIR:/data:ro" \
    "$IMAGE" >/dev/null ||
    fail 'docker run failed' "Read the message above, and check 'docker logs $CONTAINER_NAME'"

# --- 3. Wait for the UI, then open it ----------------------------------------
step "Waiting for the web UI at $UI_URL"
ready=0
for _ in {1..30}; do
    # bash's /dev/tcp would only show that docker's proxy listens; ask for the page.
    if curl -fs -o /dev/null --noproxy '*' --max-time 5 "$PROBE_URL"; then ready=1; break; fi
    sleep 1
done

if ((ready)); then
    ok "Web UI is up at $UI_URL"
else
    warn "Web UI did not respond in time. If the page does not load, reload it, or check 'docker logs $CONTAINER_NAME'"
fi

# Browsers with Web Serial API by name, never the default browser: on macOS
# that is usually Safari, which cannot open the receiver.
opened=''
for app in 'Google Chrome' 'Microsoft Edge'; do
    if open -a "$app" "$UI_URL" 2>/dev/null; then opened=$app; break; fi
done
if [[ -n $opened ]]; then
    ok "Opening $UI_URL in $opened"
else
    warn "Google Chrome not found. Install it, then open $UI_URL in it (Safari cannot connect to the receiver)"
fi
