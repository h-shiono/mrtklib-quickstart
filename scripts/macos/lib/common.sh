# shellcheck shell=bash
# ============================================================================
#  common.sh  -  shared constants and helpers, sourced by the other scripts
#
#  Every error carries a "next step" so participants can self-recover, and each
#  check mirrors a section of docs/ja/90-troubleshooting.
#
#  The container name, image and ports must match scripts/windows/lib/common.ps1
#  and scripts/linux/lib/common.sh: the shared docs chapters state them
#  OS-independently.
#
#  macOS ships bash 3.2: no mapfile, and with 'set -u' expanding an empty array
#  is an error.
# ============================================================================

# mosaic-G5 USB identifier. The receiver is one USB device exposing two serial
# ports, /dev/cu.usbmodem*.
RECEIVER_VENDOR_ID=0x152a
RECEIVER_PRODUCT_ID=0x8231

CONTAINER_NAME='mrtklib-web-ui'
IMAGE='hatognss/mrtklib-docker-ui:0.5.1'   # alt: ghcr.io/h-shiono/mrtklib-docker-ui:0.5.1
HOST_PORT=8080   # web UI (MRTKLIB Console)
OUT_PORT=2101    # TCP/IP output of the solution

# Docker Desktop installs its commands in ~/.docker/bin and adds that to PATH
# in the shell's startup file, which an already open Terminal has not read.
# Extend PATH rather than call docker by its full path: docker itself needs to
# find docker-credential-desktop there, or it cannot pull images.
PATH="$PATH:$HOME/.docker/bin:/Applications/Docker.app/Contents/Resources/bin"
export PATH

# Colors only on a terminal, so redirected output stays plain text.
if [[ -t 1 ]]; then
    C_STEP=$'\e[36m' C_OK=$'\e[32m' C_WARN=$'\e[33m' C_ERR=$'\e[31m' C_OFF=$'\e[0m'
else
    C_STEP='' C_OK='' C_WARN='' C_ERR='' C_OFF=''
fi

step() { printf '%s==> %s%s\n'  "$C_STEP" "$*" "$C_OFF"; }
ok()   { printf '%s[OK] %s%s\n' "$C_OK"   "$*" "$C_OFF"; }
warn() { printf '%s[!!] %s%s\n' "$C_WARN" "$*" "$C_OFF"; }

# fail SYMPTOM NEXT_STEP: print both and exit.
fail() {
    printf '\n%s[ERROR] %s%s\n'      "$C_ERR"  "$1" "$C_OFF"
    printf '%s  Next step: %s%s\n\n' "$C_WARN" "$2" "$C_OFF"
    exit 1
}

have() { command -v "$1" >/dev/null 2>&1; }

# check_docker: returns 0 if the Docker daemon answers. Otherwise sets
# DOCKER_SYMPTOM / DOCKER_NEXT and returns 1.
check_docker() {
    DOCKER_SYMPTOM='' DOCKER_NEXT=''
    if ! have docker; then
        DOCKER_SYMPTOM='docker command not found'
        DOCKER_NEXT='Install Docker Desktop and start it once: see docs 21-install-macos'
        return 1
    fi
    docker ps >/dev/null 2>&1 && return 0
    DOCKER_SYMPTOM='Cannot reach the Docker daemon'
    DOCKER_NEXT="Start Docker Desktop and wait for 'Engine running' at the bottom left of its window"
    return 1
}

# port_in_use PORT: true if something listens on it. netstat, not lsof: without
# sudo, lsof does not show other users' processes.
port_in_use() {
    [[ -n $(netstat -anp tcp | awk -v p="$1" '$6 == "LISTEN" && $4 ~ ("[.]" p "$")') ]]
}

# receiver_ports: print the receiver's /dev/cu.* nodes, one per line.
# ioreg prints each USB device's ids (in decimal) before the serial ports below
# it, so remember the ids of the device being read.
receiver_ports() {
    ioreg -r -c IOUSBHostDevice -l -w0 |
        awk -v vid="$((RECEIVER_VENDOR_ID))" -v pid="$((RECEIVER_PRODUCT_ID))" '
            /<class IOUSBHostDevice,/ { v = p = "" }
            /"idVendor" = /           { v = $NF }
            /"idProduct" = /          { p = $NF }
            /"IOCalloutDevice" = / && v == vid && p == pid { gsub(/"/, "", $NF); print $NF }
        ' | sort -u
}
