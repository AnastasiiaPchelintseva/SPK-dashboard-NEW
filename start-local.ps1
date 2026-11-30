# start-local.ps1 — локальный запуск дашборда без PostgreSQL и Docker.
#
#   .\start-local.ps1            # база spk-local.db рядом с проектом, http://127.0.0.1:8000
#   .\start-local.ps1 -Port 8100
#
# Нужен Python 3.12 и зависимости (python -m pip install -r requirements.txt).
# Пароль admin — ADMIN_PASSWORD из .env (или из окружения); без него вход администратора выключен.
# База SQLite — только для разработки: на сервере PostgreSQL по DB_* (см. AGENTS.md).

param(
    [int]$Port = 8000,
    [string]$Python = ""
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

if (-not $Python) {
    $candidates = @(
        (Join-Path $env:TEMP "spkvenv\Scripts\python.exe"),
        (Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"),
        "python"
    )
    $Python = $candidates | Where-Object { $_ -eq "python" -or (Test-Path $_) } | Select-Object -First 1
}

$env:DB_URL = "sqlite:///spk-local.db"
$env:PYTHONIOENCODING = "utf-8"

Write-Host "Python: $Python"
Write-Host "База:   spk-local.db (SQLite, локальный режим)"
Write-Host "Адрес:  http://127.0.0.1:$Port"

& $Python -m uvicorn spk.web:create_app --factory --port $Port
