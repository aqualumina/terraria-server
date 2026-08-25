param(
    [string]$BackupPath = "./tshock-data/tshock/backups",
    [string]$LogPath = "./tshock-data/tshock/logs",
    [int]$KeepCount = 5
)

function Cleanup-OldFiles {
    param(
        [string]$Path,
        [string]$Label,
        [int]$KeepCount
    )

    if (-not (Test-Path $Path)) {
        Write-Warning "Folder tidak ditemukan: $Path (skip $Label)"
        return
    }

    $files = Get-ChildItem -Path $Path -File | Sort-Object -Property LastWriteTime -Descending

    Write-Host "[$Label] Total files: $($files.Count)"
    Write-Host "[$Label] Keeping: $KeepCount newest files"

    if ($files.Count -gt $KeepCount) {
        $filesToDelete = $files | Select-Object -Skip $KeepCount

        foreach ($file in $filesToDelete) {
            Write-Host "[$Label] Deleting: $($file.Name) (Last modified: $($file.LastWriteTime))"
            Remove-Item -Path $file.FullName -Force
        }

        Write-Host "[$Label] Deleted $($filesToDelete.Count) old file(s)"
    } else {
        Write-Host "[$Label] No cleanup needed. Current count: $($files.Count)"
    }
}

Cleanup-OldFiles -Path $BackupPath -Label "Backups" -KeepCount $KeepCount
Cleanup-OldFiles -Path $LogPath -Label "Logs" -KeepCount $KeepCount
