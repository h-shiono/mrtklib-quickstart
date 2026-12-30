# shellcheck shell=bash
# ============================================================================
#  common.sh  -  shared constants and helpers, sourced by the other scripts
#
#  Every error carries a "next step" so participants can self-recover, and each
#  check mirrors a section of docs/ja/90-troubleshooting.
#
#  The container name, image and ports must match scripts/windows/lib/common.ps1:
#  the shared docs chapters state them OS-independently.
# ============================================================================

# mosaic-G5 USB identifier (lowercase, as sysfs prints it). The receiver is one
# USB device exposing two serial ports, /dev/ttyACM*.
RECEIVER_VENDOR_ID='152a'
RECEIVER_PRODUCT_ID='8231'

CONTAINER_NAME='mrtklib-web-ui'
IMAGE='hatognss/mrtklib-docker-ui:0.5.3'   # alt: ghcr.io/h-shiono/mrtklib-docker-ui:0.5.3
HOST_PORT=8080   # web UI (MRTKLIB Console)
OUT_PORT=2101    # TCP/IP output of the solution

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

# check_docker: returns 0 if this user can use the Docker daemon. Otherwise
# sets DOCKER_SYMPTOM / DOCKER_NEXT and returns 1.
# A daemon that is stopped and a user outside the docker group both make every
# docker command fail, but the remedies differ, so tell them apart.
check_docker() {
    DOCKER_SYMPTOM='' DOCKER_NEXT=''
    if ! have docker; then
        DOCKER_SYMPTOM='docker command not found'
        DOCKER_NEXT='Install Docker Engine: see docs 22-install-linux'
        return 1
    fi
    local err
    if err=$(LC_ALL=C docker ps 2>&1 >/dev/null); then
        return 0
    fi
    if [[ $err == *'permission denied'* ]]; then
        DOCKER_SYMPTOM="User '$(id -un)' is not allowed to use Docker"
        DOCKER_NEXT="Run 'sudo usermod -aG docker \$USER', then log out and log in again (or reboot)"
    else
        DOCKER_SYMPTOM='Cannot reach the Docker daemon'
        DOCKER_NEXT="Start it with 'sudo systemctl start docker', then check 'systemctl status docker'"
    fi
    return 1
}

# receiver_ports: print the receiver's /dev/ttyACM* nodes, one per line.
# Matched by USB id, since other devices also appear as ttyACM.
receiver_ports() {
    local tty usb
    for tty in /sys/class/tty/ttyACM*; do
        [[ -e $tty/device ]] || continue
        usb=$(readlink -f "$tty/device")/..
        if [[ $(cat "$usb/idVendor"  2>/dev/null) == "$RECEIVER_VENDOR_ID" &&
              $(cat "$usb/idProduct" 2>/dev/null) == "$RECEIVER_PRODUCT_ID" ]]; then
            printf '/dev/%s\n' "${tty##*/}"
        fi
    done
}
