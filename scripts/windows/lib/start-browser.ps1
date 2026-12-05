# ============================================================================
#  start-browser.ps1  -  default launcher: container + UI, receiver via browser
#
#  Role:
#   1. Check the few things this path needs: the docker CLI, a reachable
#      daemon, and free ports.
#   2. docker run the container. No device is passed in: the UI reads the
#      receiver through the browser's Web Serial API ("Browser serial" in the UI),
#      so the receiver's COM ports stay with Windows.
#   3. Wait for the UI to answer, then open it in Microsoft Edge.
#
#  Unlike the usbipd path (start-usbipd.bat) this needs no administrator
#  privileges, no WSL distribution of the user's own and no usbipd-win, so it
#  must not dot-source-and-run the prerequisite checks in common.ps1: those
#  would fail on exactly the minimal install this path is for. common.ps1 is
#  dot-sourced for its constants and helpers only.
#
#  Idempotency: an existing container with the same name is removed first.
# ============================================================================

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\common.ps1"

$ContainerPort = 8000
$UiUrl         = "http://localhost:$HostPort"
# Probed by address, not by name: 'localhost' resolves to ::1 first, the port is
# published on 127.0.0.1 only, and the refused IPv6 attempt alone outlasts a
# short timeout, so a probe of $UiUrl can fail on a UI that is up.
$ProbeUrl      = "http://127.0.0.1:$HostPort"

# Host directories for the container volumes: next to the extracted project,
# where the logged-in user always has access (see run-container.ps1).
$RepoRoot  = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
$DataRoot  = Join-Path $RepoRoot 'mrtklib-quickstart-data'
$Workspace = Join-Path $DataRoot 'workspace'
$DataDir   = Join-Path $DataRoot 'data'

# --- 1. Prerequisite checks --------------------------------------------------
Write-Step "Starting prerequisite checks"

# Collected rather than failing one at a time, as in common.ps1.
$problems = New-Object System.Collections.ArrayList
function Add-Problem {
    param([string]$Symptom, [string]$NextStep)
    [void]$problems.Add([pscustomobject]@{ Symptom = $Symptom; NextStep = $NextStep })
}

# Native commands writing to stderr would surface as terminating errors under
# 'Stop'. These checks read state and interpret exit codes themselves.
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
    $dockerUp = $false
    if (-not (Test-Command 'docker')) {
        Add-Problem "docker command not found" `
                    "Install Docker Desktop: see docs 20-install-windows (Docker Desktop)"
    } else {
        docker info 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $dockerUp = $true
            Write-Ok "Docker Desktop is running"
        } else {
            Add-Problem "Cannot reach the Docker daemon" `
                        "Start Docker Desktop and wait for 'Docker Desktop running': see docs 90-troubleshooting"
        }
    }

    # Both published ports must be free, or docker run fails outright.
    if (Test-Command 'Get-NetTCPConnection') {
        $ours = ''
        if ($dockerUp) {
            $ours = (docker ps -q --filter "name=^$ContainerName$" 2>$null | Out-String).Trim()
        }
        $busy = @()
        foreach ($port in @($HostPort, $OutPort)) {
            $listener = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
            if ($listener) { $busy += $port }
        }
        if ($busy.Count -eq 0) {
            Write-Ok "Ports $HostPort, $OutPort are free"
        } elseif ($ours) {
            Write-Warn "Port(s) $($busy -join ', ') in use, but an existing '$ContainerName' container will be removed at startup"
        } else {
            Add-Problem "Port(s) $($busy -join ', ') already in use" `
                        "Free the port, or change `$HostPort / `$OutPort in lib\common.ps1: see docs 90-troubleshooting"
        }
    }

    # The receiver. Not a failure when absent: the UI is useful without one,
    # and the port is only opened later, from the browser. But the common
    # cause is worth naming here, where it can still be fixed: a receiver
    # attached to WSL by start-usbipd.bat has no COM port on Windows.
    $com = @(Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue |
                Where-Object { $_.PNPDeviceID -match $ReceiverIdPattern -and $_.Name -match '\(COM\d+\)' } |
                ForEach-Object { if ($_.Name -match '\((COM\d+)\)') { $matches[1] } })
    if ($com.Count -gt 0) {
        Write-Ok "Receiver COM port(s): $($com -join ', ')"
    } else {
        Write-Warn "No receiver COM port found. Connect the receiver by USB; if it was attached to WSL (start-usbipd.bat), run detach.bat first"
    }
} finally {
    $ErrorActionPreference = $prevEap
}

if ($problems.Count -gt 0) {
    Write-Host ""
    Write-Host "[ERROR] Prerequisite checks failed ($($problems.Count) problem(s))" -ForegroundColor Red
    $n = 1
    foreach ($p in $problems) {
        Write-Host "  $n. $($p.Symptom)" -ForegroundColor Red
        Write-Host "     Next step: $($p.NextStep)" -ForegroundColor Yellow
        $n++
    }
    Write-Host ""
    exit 1   # not `throw`, for the reason given on Fail-With-Hint
}
Write-Ok "Prerequisite checks passed"

# --- 2. Run the container ----------------------------------------------------
Write-Step "Starting the mrtklib-docker-ui container"

$existing = (docker ps -aq --filter "name=^$ContainerName$" | Out-String).Trim()
if ($existing) {
    Write-Step "Removing existing container '$ContainerName'"
    docker rm -f $ContainerName | Out-Null
}

New-Item -ItemType Directory -Force -Path $Workspace, $DataDir | Out-Null

# The UI is published on this computer only (127.0.0.1). Web Serial API needs the
# page on localhost anyway, and the UI has no login unless a token is set.
# $OutPort is the solution's TCP output (docs 81-appendix-output), published
# as the usbipd path publishes it, so that appendix holds for both.
# Pull as its own, visible step. Left to `docker run`, a first-time download
# of the image looks exactly like a hang.
if (-not (docker images -q $Image | Out-String).Trim()) {
    Write-Step "Downloading the image ($Image); this takes a few minutes the first time"
    docker pull $Image
    if ($LASTEXITCODE -ne 0) {
        Fail-With-Hint "docker pull failed (exit $LASTEXITCODE)" `
                       "Check the internet connection and that Docker Desktop is running"
    }
}

# docker run can wait here, silently, for two different reasons, so name both.
#  - The first run asks, once per mounted folder, whether Docker Desktop may
#    share it; docker run waits until each dialog is answered.
#  - Without WSL, Docker Desktop reports itself running and `docker info`
#    succeeds, yet docker run hangs forever after creating the container (seen
#    with the Microsoft Store install on a clean PC).
Write-Step "docker run ($Image)"
Write-Host "    If this waits, answer the Docker Desktop dialogs asking to share a folder (they may be behind this window)." -ForegroundColor DarkGray
Write-Host "    If there is none and it still waits after a minute, WSL is probably not installed: see docs 90-troubleshooting." -ForegroundColor DarkGray
$runArgs = @(
    'run', '-d', '--name', $ContainerName,
    '-p', "127.0.0.1:${HostPort}:${ContainerPort}",
    '-p', "${OutPort}:${OutPort}",
    '-v', "${Workspace}:/workspace:rw",
    '-v', "${DataDir}:/data:ro",
    $Image
)
docker @runArgs | Out-Null
if ($LASTEXITCODE -ne 0) {
    Fail-With-Hint "docker run failed (exit $LASTEXITCODE)" `
                   "Check 'docker logs $ContainerName' and that Docker Desktop is running"
}

# --- 3. Wait for the UI, then open it in Edge --------------------------------
Write-Step "Waiting for the web UI at $UiUrl"
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest's progress bar
$ready = $false
foreach ($i in 1..30) {
    try {
        $r = Invoke-WebRequest -Uri $ProbeUrl -UseBasicParsing -TimeoutSec 5
        if ($r.StatusCode -ge 200 -and $r.StatusCode -lt 500) { $ready = $true; break }
    } catch {
        Start-Sleep -Seconds 1
    }
}
if ($ready) {
    Write-Ok "Web UI is up; opening $UiUrl in Microsoft Edge"
} else {
    # Open the browser anyway: the page is one reload away once the UI is up.
    Write-Warn "Web UI did not respond in time; opening $UiUrl anyway. If the page does not load, reload it, or check 'docker logs $ContainerName'"
}

# Edge by name, not the default browser: the UI's "Browser serial" input needs
# the Web Serial API, which not every browser (or every version of one) has.
# Edge ships with Windows and is what the guide was verified with. Tried three
# ways, since 'msedge' resolves only where Edge registered its App Path.
$opened = $false
foreach ($target in @(
        @{ File = 'msedge';                  Args = $UiUrl },
        @{ File = "microsoft-edge:$UiUrl";   Args = $null  },
        @{ File = $UiUrl;                    Args = $null  })) {   # default browser
    try {
        if ($target.Args) { Start-Process $target.File $target.Args }
        else              { Start-Process $target.File }
        $opened = $true
        break
    } catch { }
}
if (-not $opened) {
    Write-Warn "Could not open a browser. Open $UiUrl in a browser that supports Web Serial API (Edge, Chrome, recent Firefox)"
}
