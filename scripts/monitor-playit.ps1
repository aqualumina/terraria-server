param(
    [string]$ContainerName = "playit-tunnel",
    [int]$LogLinesToCheck = 15
)

Write-Host "Checking playit-tunnel status at $(Get-Date)..."

# Cek apakah container jalan
$containerStatus = docker inspect -f '{{.State.Running}}' $ContainerName 2>$null

if (-not $containerStatus -or $containerStatus -ne "true") {
    Write-Warning "Container $ContainerName tidak running. Restarting..."
    docker compose -f "D:\Docker\terraria-server\docker-compose.yml" restart playit
    Write-Host "Restart command sent."
    exit 0
}

# Ambil log terbaru saja
$logs = docker logs $ContainerName --tail $LogLinesToCheck 2>&1
$logText = $logs -join "`n"

# Cari index terakhir dari sinyal "connected" (tunnel sehat)
$lastConnectedIndex = -1
$lastErrorIndex = -1

for ($i = 0; $i -lt $logs.Count; $i++) {
    if ($logs[$i] -match "playit connected|tunnels loaded") {
        $lastConnectedIndex = $i
    }
    if ($logs[$i] -match "NetworkUnreachable|failed to ping tunnel server|BrokenPipe|connection reset") {
        $lastErrorIndex = $i
    }
}

Write-Host "Last 'connected' signal at line index: $lastConnectedIndex"
Write-Host "Last 'error' signal at line index: $lastErrorIndex"

# Restart hanya jika error TERAKHIR terjadi SETELAH sinyal connected terakhir
# (artinya tunnel error dan tidak recover)
if ($lastErrorIndex -gt $lastConnectedIndex) {
    Write-Warning "Tunnel disconnected and not recovered. Restarting playit-tunnel..."
    docker compose -f "D:\Docker\terraria-server\docker-compose.yml" restart playit
    Write-Host "Restart completed at $(Get-Date)"
} else {
    Write-Host "Tunnel appears healthy (connected after last error, or no error found). No action needed."
}
