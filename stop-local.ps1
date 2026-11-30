# stop-local.ps1 — остановить локальный дашборд (процесс uvicorn на порту 8000).
#
#   .\stop-local.ps1            # остановить сервис на порту 8000
#   .\stop-local.ps1 -Port 8100

param(
    [int]$Port = 8000
)

$ErrorActionPreference = "Stop"

$conns = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if (-not $conns) {
    Write-Host "На порту $Port ничего не запущено."
    return
}

$pids = $conns | Select-Object -ExpandProperty OwningProcess -Unique
foreach ($procId in $pids) {
    $p = Get-Process -Id $procId -ErrorAction SilentlyContinue
    if (-not $p) { continue }
    Write-Host "Останавливаю $($p.ProcessName) (PID $procId)"
    Stop-Process -Id $procId -Force
}

Write-Host "Дашборд на порту $Port остановлен."
