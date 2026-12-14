# Prepara las BD de Trabajo Social dentro de Docker (primaria + réplica con replicación
# transaccional) aplicando TODOS los scripts de db/ en el orden correcto.
# Requiere que los contenedores ya estén arriba (.\integracion\levantar.ps1).
#   .\integracion\inicializar-bd.ps1            # BD limpia (primera vez)
#   .\integracion\inicializar-bd.ps1 -SoloSps   # solo vuelve a aplicar SPs (idempotente)
param([switch]$SoloSps)

# 'Continue' a proposito: en Windows PowerShell 5.1, con 'Stop' cualquier linea de stderr de docker aborta.
# Los errores reales se detectan con $LASTEXITCODE y 'throw'.
$ErrorActionPreference = 'Continue'
$raiz = Split-Path -Parent $PSScriptRoot
$db   = Join-Path $raiz 'db'
$sa   = 'Admin_TAIH_2026!'
$P    = 'taih-sqlprimary'
$R    = 'taih-sqlreplica'

function Invoke-Sql([string]$contenedor, [string]$query, [string]$base = 'master') {
  $out = docker exec $contenedor /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $sa -C -b -I -d $base -h -1 -W -Q "SET NOCOUNT ON; $query" 2>&1
  if ($LASTEXITCODE -ne 0) { throw "[$contenedor] $query`n$out" }
  return ($out | Where-Object { $_ -and $_ -notmatch '^\s*$' })
}

function Invoke-Script([string]$contenedor, [string]$relativo, [string]$base = 'master') {
  $archivo = Join-Path $db $relativo
  $nombre  = Split-Path $archivo -Leaf
  Write-Host ("  {0,-14} {1}" -f $contenedor.Replace('taih-',''), $relativo)
  docker cp $archivo "${contenedor}:/tmp/$nombre" | Out-Null
  $out = docker exec $contenedor /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $sa -C -b -I -d $base -i "/tmp/$nombre" 2>&1
  if ($LASTEXITCODE -ne 0) { throw "Falló $relativo en ${contenedor}:`n$($out -join "`n")" }
}

function Wait-Sql([string]$contenedor) {
  for ($i = 0; $i -lt 60; $i++) {
    docker exec $contenedor /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $sa -C -Q "SELECT 1" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { return }
    Start-Sleep 3
  }
  throw "$contenedor no respondió."
}

function Wait-Until([string]$descripcion, [scriptblock]$condicion, [int]$segundos = 240) {
  Write-Host "  esperando: $descripcion..." -NoNewline
  $fin = (Get-Date).AddSeconds($segundos)
  while ((Get-Date) -lt $fin) {
    try { if (& $condicion) { Write-Host ' listo'; return } } catch { }
    Start-Sleep 5; Write-Host '.' -NoNewline
  }
  throw "Se agotó el tiempo esperando: $descripcion"
}

$primariaTs  = @('replica-setup/primary/init.sql', 'replica-setup/primary/01-PRIMARY-actualizar-sp.sql',
                 'replica-setup/primary/03-PRIMARY-folio.sql', 'replica-setup/primary/04-PRIMARY-farmacia.sql',
                 'recursos-humanos/00-rh-esquema.sql', 'replica-setup/primary/08-PRIMARY-integracion.sql',
                 'replica-setup/primary/10-PRIMARY-datos-prueba.sql', 'replica-setup/primary/11-PRIMARY-personal-prueba.sql',
                 'replica-setup/primary/12-PRIMARY-solicitud-intervencion.sql', 'replica-setup/primary/14-PRIMARY-avisos-externos.sql',
                 'replica-setup/primary/15-PRIMARY-listas-integracion.sql', 'replica-setup/primary/16-PRIMARY-plan-egreso-equipo.sql',
                 'replica-setup/primary/17-PRIMARY-solicitud-intervencion-estado.sql',
                 'recursos-humanos/01-rh-lecturas.sql', 'recursos-humanos/02-rh-escrituras.sql',
                 'replica-setup/primary/20-PRIMARY-rh-escrituras.sql',
                 'trabajo-social/01_esquema.sql', 'trabajo-social/02_primaria.sql',
                 'trabajo-social/04_salida_primaria.sql', 'trabajo-social/05_alertas_primaria.sql')
$replicaSps  = @('replica-setup/replica/02-REPLICA-desplegar-lecturas.sql', 'replica-setup/replica/05-REPLICA-farmacia.sql',
                 'replica-setup/replica/09-REPLICA-integracion.sql', 'replica-setup/replica/13-REPLICA-personal-rol.sql',
                 'recursos-humanos/01-rh-lecturas.sql', 'replica-setup/replica/20-REPLICA-rh-lecturas.sql',
                 'replica-setup/replica/21-REPLICA-casos-x-paciente.sql', 'trabajo-social/03_replica.sql',
                 'trabajo-social/06_quirofano_replica.sql', 'trabajo-social/07_piso_replica.sql')

Write-Host '== Esperando a SQL Server'
Wait-Sql $P; Wait-Sql $R

if ($SoloSps) {
  Write-Host '== Reaplicando SPs (primaria y réplica)'
  $primariaTs | Where-Object { $_ -notmatch 'datos-prueba|personal-prueba' } | ForEach-Object { Invoke-Script $P $_ 'TAIH_TrabajoSocial' }
  $replicaSps | ForEach-Object { Invoke-Script $R $_ 'TAIH_TrabajoSocial' }
  docker restart taih-ts-api | Out-Null
  Write-Host 'Listo.'; exit 0
}

# Cada fase revisa si ya se hizo: si el script se corta a medias, al volver a correrlo continúa.
# El último SP que se instala en la réplica marca que todo terminó.
$terminada = Invoke-Sql $R "SELECT CASE WHEN OBJECT_ID('TAIH_TrabajoSocial.dbo.get_ts_formato_piso') IS NULL THEN 0 ELSE 1 END"
$yaPublicada = (Invoke-Sql $P "SELECT COUNT(*) FROM sys.databases WHERE name='TAIH_TrabajoSocial' AND is_published=1") -eq '1'
if ($terminada -eq '1') {
  Write-Host 'La BD ya está inicializada y replicando. Usa -SoloSps para reaplicar SPs, o .\integracion\levantar.ps1 -Bajar -BorrarDatos para empezar de cero.' -ForegroundColor Yellow
  exit 0
}

if (-not $yaPublicada) {
Write-Host '== 1/6 @@SERVERNAME (la replicación lo exige) y reinicio'
$cambio = $false
if ((Invoke-Sql $P 'SELECT @@SERVERNAME') -ne 'sqlprimary') { Invoke-Script $P 'replica-setup/primary/01-servername.sql'; $cambio = $true }
if ((Invoke-Sql $R 'SELECT @@SERVERNAME') -ne 'sqlreplica') { Invoke-Script $R 'replica-setup/replica/01-servername.sql'; $cambio = $true }
if ($cambio) { docker restart $P $R | Out-Null; Wait-Sql $P; Wait-Sql $R }
docker exec -u root $P bash -c "mkdir -p /var/opt/mssql/repldata && chown -R mssql /var/opt/mssql/repldata" | Out-Null

Write-Host '== 2/6 Esquema, datos de prueba y SPs en la PRIMARIA'
$primariaTs | ForEach-Object { Invoke-Script $P $_ $(if ($_ -like '*init.sql') { 'master' } else { 'TAIH_TrabajoSocial' }) }

Write-Host '== 3/6 BD destino en la RÉPLICA'
Invoke-Script $R 'replica-setup/replica/02-create-db.sql'

Write-Host '== 4/6 Distribuidor, publicación y snapshot'
Invoke-Script $P 'replica-setup/primary/02-distribution.sql'
Invoke-Script $P 'replica-setup/primary/03-publication.sql' 'TAIH_TrabajoSocial'
}
Invoke-Script $P 'trabajo-social/08_publicacion.sql' 'TAIH_TrabajoSocial'
# 03-publication.sql ya lanzó un snapshot: hay que esperarlo y generar otro que incluya los
# artículos de 08_publicacion.sql (SQL Agent rechaza la petición mientras haya uno en curso).
$listos = "SELECT COUNT(*) FROM distribution.dbo.MSsnapshot_history WHERE runstatus = 2"
$suscrita = (Invoke-Sql $P "SELECT COUNT(*) FROM dbo.syssubscriptions WHERE srvname = 'sqlreplica'" 'TAIH_TrabajoSocial') -ne '0'
if (-not $suscrita) {
Wait-Until 'primer snapshot' { [int](Invoke-Sql $P $listos) -ge 1 }
$antes = [int](Invoke-Sql $P $listos)
Wait-Until 'SQL Agent acepte el snapshot final' {
  Invoke-Sql $P "EXEC sp_startpublication_snapshot @publication = N'TAIH_pub'" 'TAIH_TrabajoSocial' | Out-Null; $true
}
Wait-Until 'snapshot final' { [int](Invoke-Sql $P $listos) -gt $antes }

Write-Host '== 5/6 Suscripción push hacia la réplica'
Invoke-Script $P 'replica-setup/primary/04-subscription.sql' 'TAIH_TrabajoSocial'
}
Wait-Until 'tablas replicadas en la réplica' {
  (Invoke-Sql $R "SELECT CASE WHEN OBJECT_ID('dbo.ts_operacion') IS NOT NULL AND OBJECT_ID('dbo.paciente_derechohabiencia') IS NOT NULL THEN 1 ELSE 0 END" 'TAIH_TrabajoSocial') -eq '1'
} 300

Write-Host '== 6/6 Usuario de la app y SPs de lectura en la RÉPLICA'
$replicaSps | ForEach-Object { Invoke-Script $R $_ 'TAIH_TrabajoSocial' }

Write-Host '== Comprobación'
Wait-Until 'datos de prueba en la réplica' {
  (Invoke-Sql $R "SELECT COUNT(*) FROM dbo.paciente_paciente WHERE id_paciente IN (2001,2002)" 'TAIH_TrabajoSocial') -eq '2'
} 120
docker restart taih-ts-api | Out-Null
Write-Host ''
Write-Host 'BD lista: primaria y réplica replicando. API reiniciada.' -ForegroundColor Green
