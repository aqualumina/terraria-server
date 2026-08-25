# Auto-restart DIBATALKAN
#
# TShock tidak bisa auto-select world setelah restart container,
# sehingga restart terjadwal akan membuat server stuck menunggu input manual.
#
# Jika restart server diperlukan, jalankan manual:
#   docker compose restart tshock
# lalu docker attach tshock-server dan pilih world secara manual.
#
# Script ini disimpan untuk referensi, TIDAK untuk dijadwalkan di Task Scheduler.

param(
    [int]$GracefulShutdownSeconds = 30
)

Write-Host "Starting graceful server restart..."
Write-Host "Stopping tshock-server with $GracefulShutdownSeconds seconds grace period..."

cd D:\Docker\terraria-server

docker compose restart tshock

if ($LASTEXITCODE -eq 0) {
    Write-Host "Server restarted. NOTE: You need to 'docker attach tshock-server' and select the world manually."
} else {
    Write-Error "Failed to restart container"
    exit 1
}
