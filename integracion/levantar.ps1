# Levanta Trabajo Social (BD primaria + réplica + API + frontend).
# Corre desde la raíz del repo:  .\integracion\levantar.ps1
#   -Bajar      baja todo (los datos de la BD se quedan en los volúmenes)
#   -Bajar -BorrarDatos  baja todo y BORRA los volúmenes de la BD (empezar de cero)
param([switch]$Bajar, [switch]$BorrarDatos)

$raiz = Split-Path -Parent $PSScriptRoot
$args_ = @('compose',
  '-f', (Join-Path $raiz 'db\replica-setup\docker-compose.yml'),
  '-f', (Join-Path $raiz 'integracion\docker-compose.integracion.yml'))
$envFile = Join-Path $raiz 'integracion\.env'
if (Test-Path $envFile) { $args_ += @('--env-file', $envFile) }

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
  Write-Error 'No se encontró docker. Instala Docker Desktop y vuelve a abrir la terminal.'; exit 1
}

if ($Bajar) { if ($BorrarDatos) { & docker @args_ down -v } else { & docker @args_ down }; exit $LASTEXITCODE }

& docker @args_ up -d --build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& docker @args_ ps
Write-Host ''
Write-Host 'Swagger TS:   http://localhost:5080/swagger'
Write-Host 'Frontend TS:  http://localhost:4200'
Write-Host 'BD (1a vez):  .\integracion\inicializar-bd.ps1'
Write-Host 'Probar:       .\integracion\recorrido-paciente.ps1'
