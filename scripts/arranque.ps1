# Arranque en segundo plano al iniciar sesión en Windows (para el escaneo diario): espera a Docker, arranca la base de
# datos y la app en el puerto 3001 sin ventana, y abre Chrome sin ventana para que la extensión pueda escanear a su hora.
# Se registra una vez con scripts/registra-arranque.ps1. Log: .data/arranque.log
$ErrorActionPreference = 'Continue'
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
New-Item -ItemType Directory -Force .data | Out-Null
$log = Join-Path $raiz '.data/arranque.log'
"[$(Get-Date -Format s)] arranque" | Out-File -Append -Encoding utf8 $log

# Ya arrancada (p. ej. a mano): nada que hacer
try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 http://localhost:3001/api/escaneo-diario | Out-Null; "ya estaba en marcha" | Out-File -Append -Encoding utf8 $log; exit 0 } catch {}

# Docker Desktop: abrirlo si no está y esperar (hasta 5 min)
$dd = "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
docker info *> $null
if ($LASTEXITCODE -ne 0 -and (Test-Path $dd)) { Start-Process $dd -WindowStyle Hidden }
for ($i = 0; $i -lt 60; $i++) { docker info *> $null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep 5 }

# Chrome sin ventana (si no está abierto): la extensión vive aunque no haya ninguna ventana
if (-not (Get-Process chrome -ErrorAction SilentlyContinue)) {
  $chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LocalAppData\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($chrome) { Start-Process $chrome '--no-startup-window' }
}

# App (pnpm dev: arranca PostgreSQL, aplica migraciones y sirve en 3001)
Start-Process -WindowStyle Hidden -FilePath 'cmd.exe' -ArgumentList '/c', "pnpm dev --port 3001 >> `"$log`" 2>&1" -WorkingDirectory $raiz
