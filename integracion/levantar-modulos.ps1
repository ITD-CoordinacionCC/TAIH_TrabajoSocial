# Levanta los módulos REALES de los demás equipos (clonados en ..\TAIH_Modulos) y apunta TS a ellos.
#   .\integracion\levantar-modulos.ps1                       los que consume TS
#   .\integracion\levantar-modulos.ps1 -Modulo piso,almacen  solo esos
#   .\integracion\levantar-modulos.ps1 -Modulo farmacia      los que le piden datos a TS también se pueden
#   .\integracion\levantar-modulos.ps1 -Modulo farmacia -Bajar   detiene sin borrar datos
# No modifica el código de nadie: solo crea .env locales (ignorados por git) con claves al azar.
# Orden: TS primero (.\integracion\levantar.ps1 e inicializar-bd.ps1), luego este.
param(
  [ValidateSet('seguridad', 'consulta-externa', 'quirofano', 'almacen', 'expediente', 'piso', 'farmacia', 'imagenologia', 'urgencias', 'banco-sangre')]
  [string[]]$Modulo = @('seguridad', 'consulta-externa', 'quirofano', 'almacen', 'expediente', 'piso'),
  [string]$Modulos = (Join-Path $PSScriptRoot '..\..\TAIH_Modulos'),
  [switch]$Bajar
)
$ErrorActionPreference = 'Continue'   # docker escribe avisos en stderr; los errores se ven en $LASTEXITCODE
$Modulos = (Resolve-Path $Modulos -ErrorAction Stop).Path
$ts = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$ajustes = Join-Path $PSScriptRoot 'modulos'
$envTs = Join-Path $PSScriptRoot '.env'
$utf8 = New-Object Text.UTF8Encoding $false
$h = 'http://host.docker.internal'

function Clave([int]$n = 28) {
  $abc = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
  $b = New-Object byte[] $n; $g = [Security.Cryptography.RandomNumberGenerator]::Create(); $g.GetBytes($b); $g.Dispose()
  -join ($b | ForEach-Object { $abc[$_ % $abc.Length] })
}
function Leer([string]$archivo, [string]$clave) {
  if (-not (Test-Path $archivo)) { return '' }
  $l = Get-Content $archivo | Where-Object { $_ -like "$clave=*" } | Select-Object -First 1
  if ($l) { $l.Substring($clave.Length + 1) } else { '' }
}
function Poner([string]$archivo, [string]$clave, [string]$valor) {
  $lineas = @(); if (Test-Path $archivo) { $lineas = @(Get-Content $archivo | Where-Object { $_ -notlike "$clave=*" }) }
  [IO.File]::WriteAllLines($archivo, [string[]]($lineas + "$clave=$valor"), $utf8)
}
# Crea el .env solo si no existe: nunca pisa el de nadie.
function Crear-Env([string]$archivo, [string[]]$lineas) {
  if (-not (Test-Path $archivo)) { [IO.File]::WriteAllLines($archivo, $lineas, $utf8); Write-Host "  creado $archivo" }
}
function Compose([string[]]$a) {
  if ($Bajar) { & docker compose @a stop } else { & docker compose @a up -d --build --quiet-pull }
  if ($LASTEXITCODE -ne 0) { throw "docker compose fallo ($LASTEXITCODE)" }
}
# La llave HS256 común (Consulta Externa la usa y Quirófano la acepta) es la del .env de CE.
$envCe = Join-Path $Modulos 'TAIH_ConsultaExterna\.env'
$secretos = Join-Path $Modulos 'secretos-integracion.env'

$pasos = @{
  'seguridad' = {
    $d = Join-Path $Modulos 'TAIH_Seguridad'
    if (-not (Test-Path "$d\secretos\jwt-privada.pem")) {
      throw "Falta $d\secretos\jwt-privada.pem. Generala una vez (Git Bash): openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out secretos/jwt-privada.pem"
    }
    Crear-Env "$d\.env" @("POSTGRES_PASSWORD=$(Clave)", "REPLICACION_PASSWORD=$(Clave)", "APP_DB_PASSWORD=$(Clave)",
      'BOOTSTRAP_ADMIN_USUARIO=admin.seg', 'BOOTSTRAP_ADMIN_PERSONAL_UUID=9c411fec-10ea-4288-8ea4-f578683085cd', "BOOTSTRAP_ADMIN_PASSWORD=$(Clave 16)aA1#")
    Compose @('-f', "$d\docker-compose.yml", '-f', "$ajustes\seguridad.yml")
    if (-not $Bajar) {
      if (-not (Leer $secretos 'TS_BACKEND_SECRET')) { Start-Sleep 10; & (Join-Path $ajustes 'registrar-en-seguridad.ps1') -Modulos $Modulos }
      Poner $envTs 'TS_SEGURIDAD_TOKEN_URL' "${h}:5089/connect/token"
    }
  }
  'consulta-externa' = {
    $d = Join-Path $Modulos 'TAIH_ConsultaExterna'
    Crear-Env "$d\.env" @('API_PUERTO=5180', 'WEB_PUERTO=5181', 'POSTGRES_DB=consulta_externa', 'POSTGRES_USER=ce_admin', "POSTGRES_PASSWORD=$(Clave)",
      'DB_APP_USUARIO=ce_app', "DB_APP_CONTRASENA=$(Clave)", 'REPLICACION_USUARIO=ce_repl', "REPLICACION_CONTRASENA=$(Clave)", "JWT_LLAVE_FIRMA=$(Clave 80)",
      "USUARIOS_INICIALES=recepcion.demo|CE_RECEPCION|Recepcion Demo|$(Clave 16);medico.demo|CE_MEDICO|Medico Demo|$(Clave 16)|1234567|Medicina General;ts.servicio|SERVICIO|Trabajo Social|$(Clave 20)",
      'DATOS_DEMO=true', "TRABAJO_SOCIAL_URL=${h}:5080/", "FARMACIA_URL=${h}:5109/", "EXPEDIENTE_URL=${h}:5104/", "IMAGENOLOGIA_URL=${h}:5027/",
      "QUIROFANO_URL=${h}:5107/", "PISO_HOSPITALARIO_URL=${h}:5106/", "URGENCIAS_URL=${h}:5111/")
    Publicar $d @('ConsultaExterna.Api', 'ConsultaExterna.Web')
    Push-Location $d; try { Compose @() } finally { Pop-Location }
    if (-not $Bajar) {
      $cuenta = ((Leer $envCe 'USUARIOS_INICIALES') -split ';' | Where-Object { $_ -like 'ts.servicio|*' }) -split '\|'
      Poner $envTs 'TS_URL_CONSULTA_EXTERNA' "${h}:5180"
      Poner $envTs 'TS_CE_USUARIO' $cuenta[0]; Poner $envTs 'TS_CE_CONTRASENA' $cuenta[3]
    }
  }
  'quirofano' = {
    $d = Join-Path $Modulos 'TAIH_Quirofano'
    Crear-Env "$d\.env" @('QX_WEB_COOKIE_SOLO_HTTPS=false', 'QX_DB_USUARIO=qx_admin', "QX_DB_PASSWORD=$(Clave)", 'REPLICACION_USUARIO=qx_repl', "REPLICACION_PASSWORD=$(Clave)",
      'QX_DB_API_USUARIO=qx_api', "QX_DB_API_PASSWORD=$(Clave)", "QX_JWT_LLAVE=$(Clave 44)", "QX_LLAVE_SERVICIO=$(Clave 44)", "QX_LLAVE_COMUN=$(Leer $envCe 'JWT_LLAVE_FIRMA')",
      'QX_MODULOS_LLAVE_COMUN=CE,URG', 'QX_PROGRAMA_SIN_TOKEN=true', "QX_URL_TRABAJO_SOCIAL=${h}:5080", "QX_URL_EXPEDIENTE=${h}:5104", "QX_URL_ALMACEN=${h}:5110",
      "QX_URL_PISO=${h}:5106", "QX_URL_FARMACIA=${h}:5109", "QX_URL_BANCO_SANGRE=${h}:5108", "QX_URL_IMAGENOLOGIA=${h}:5027")
    Publicar $d @('Quirofano.Api', 'Quirofano.Web')
    Push-Location $d; try { Compose @() } finally { Pop-Location }
    if (-not $Bajar) { Poner $envTs 'TS_URL_QUIROFANO' "${h}:5107" }
  }
  'almacen' = {
    $d = Join-Path $Modulos 'TAIH_Almacen'
    Crear-Env "$d\.env" @("ALMACEN_ADMIN_PASSWORD=$(Clave)", "ALMACEN_LECTOR_PASSWORD=$(Clave)", "ALMACEN_ESCRITOR_PASSWORD=$(Clave)", "ALMACEN_REPLICA_PASSWORD=$(Clave)",
      'ALMACEN_BASE_APLICACION=hsp_almacen', 'ALMACEN_API_PUERTO=5110', 'ALMACEN_WEB_PUERTO=5210')
    Compose @('-p', 'taih-almacen', '-f', "$d\compose.almacen-v2.yaml", '-f', "$d\compose.aplicacion-local.yaml", '-f', "$ajustes\almacen.yml")
    if (-not $Bajar) { Migrar-Almacen $d; Poner $envTs 'TS_URL_ALMACEN' "${h}:5110" }
  }
  'expediente' = {
    $d = Join-Path $Modulos 'TAIH_ExpedienteClinico'
    Compose @('-f', "$d\docker-compose.yml", '-f', "$d\docker-compose.completo.yml", '-f', "$ajustes\expediente.yml")
    if (-not $Bajar) { Poner $envTs 'TS_URL_EXPEDIENTE' "${h}:5104" }
  }
  'piso' = {
    Sin-Docker @('piso-api', 'piso-web')
    if (-not $Bajar) { Poner $envTs 'TS_URL_PISO' "${h}:5106" }
  }
  'farmacia' = { Sin-Docker @('farmacia-api', 'farmacia-web') }
  'banco-sangre' = { Sin-Docker @('banco-api', 'banco-web') }
  'imagenologia' = {
    $d = Join-Path $Modulos 'TAIH_Imagenologia'
    & git -C $d submodule update --init --depth 1   # librería de Seguridad que usa su Dockerfile
    Crear-Env "$d\.env" @("POSTGRES_PASSWORD=$(Clave)", 'POSTGRES_PORT=5439', "SEGURIDAD_URL=${h}:5089")
    Compose @('-f', "$d\compose.yaml")
  }
  'urgencias' = {
    $d = Join-Path $Modulos 'TAIH_Urgencias'
    $u = 'ModulosExternos__Modulos__'
    $mongo = Clave
    Crear-Env "$d\.env" @('MONGO_ROOT_USER=urgencias_admin', "MONGO_ROOT_PASSWORD=$mongo", "MONGO_REPLICA_KEY=$(Clave 64)", 'MongoDb__DatabaseName=urgencias_issste',
      'ASPNETCORE_ENVIRONMENT=Development', 'URGENCIAS_PUERTO=5111', 'Jwt__Issuer=hospital-seguridad', 'Jwt__Audience=hospital-api', 'Jwt__RequireHttpsMetadata=false',
      "Jwt__Authority=${h}:5089", 'ModulosExternos__UsarSimulados=true',
      "${u}TrabajoSocial__BaseUrl=${h}:5080", "${u}TrabajoSocial__UsarHttp=true", "${u}TrabajoSocial__TimeoutSegundos=5")
    # Expediente real (trae interruptor por módulo); el token lo da Seguridad con la cuenta urg-web.
    $e = "${u}ExpedienteClinico__"
    Poner "$d\.env" "${e}BaseUrl" "${h}:5104"; Poner "$d\.env" "${e}UsarHttp" 'true'; Poner "$d\.env" "${e}TokenUrl" "${h}:5089/connect/token"
    Poner "$d\.env" "${e}ClientId" 'urg-web'; Poner "$d\.env" "${e}ClientSecret" (Leer $secretos 'URG_WEB_SECRET')
    Compose @('-f', "$d\docker-compose.yml", '-f', "$ajustes\urgencias.yml")
  }
}
# El compose v2 de Almacén solo aplica parte de sus migraciones en una base nueva: aquí se aplican
# las que faltan (003 a 026, en orden) y su seed de préstamo para TS. Solo la primera vez.
function Migrar-Almacen([string]$d) {
  $psql = { param($sql) & docker exec taih-almacen-principal-1 psql -U almacen_admin -d hsp_almacen -tAc $sql }
  if ("$(& $psql "SELECT to_regclass('almacen.solicitud_equipo')")".Trim()) { return }
  $yaCompose = Get-Content "$d\compose.almacen-v2.yaml" | ForEach-Object { if ($_ -match 'Migraciones/(\S+?\.sql):') { $Matches[1] } }
  $archivos = @(Get-ChildItem "$d\TAIH_Almacen.Api.Infraestructura\PostgreSql\Migraciones\*.sql" | Sort-Object Name |
    Where-Object { $_.Name -match '^0\d\d_' -and $_.Name -notlike '00[12]_*' -and $yaCompose -notcontains $_.Name }) + @(Get-Item "$d\infra\postgres\v2\datos-prueba-prestamo-ts.sql")
  foreach ($a in $archivos) {
    & docker cp $a.FullName 'taih-almacen-principal-1:/tmp/m.sql' 2>$null | Out-Null
    & docker exec taih-almacen-principal-1 psql -U almacen_admin -d hsp_almacen -v ON_ERROR_STOP=1 -q -f /tmp/m.sql | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "fallo la migracion $($a.Name)" }
  }
  Write-Host "  Almacen: $($archivos.Count) scripts aplicados"
}

function Publicar([string]$d, [string[]]$proyectos) {
  if ($Bajar) { return }
  foreach ($p in $proyectos) {
    & dotnet publish (Join-Path $d $p) -c Release -o (Join-Path $d "publish\$p") --nologo -v q | Where-Object { $_ -match 'error' }
    if ($LASTEXITCODE -ne 0) { throw "no compila $p" }
  }
}
function Sin-Docker([string[]]$servicios) {
  $env:MODULOS = $Modulos.Replace('\', '/'); $env:TS_REPO = $ts.Replace('\', '/')
  $sa = [regex]::Match([IO.File]::ReadAllText("$ts\db\replica-setup\docker-compose.yml"), 'SA_PASSWORD[=:]\s*"?([^"\r\n]+)').Groups[1].Value.Trim()
  $env:PISO_BD = "Server=host.docker.internal,14330;Database=hospital_piso;User Id=sa;Password=$sa;TrustServerCertificate=True"
  $a = @('--env-file', $secretos, '-f', "$ajustes\sin-docker.yml")
  if ($Bajar) { & docker compose @a stop @servicios } else { & docker compose @a up -d --build --quiet-pull @servicios }
  if ($LASTEXITCODE -ne 0) { throw "docker compose fallo ($LASTEXITCODE)" }
}

$fallas = 0
foreach ($m in $Modulo) {
  Write-Host "== $m" -ForegroundColor Cyan
  try { & $pasos[$m] } catch { Write-Host "[FALLA] ${m}: $($_.Exception.Message)" -ForegroundColor Red; $fallas++ }
}
if (-not $Bajar) {
  Write-Host '== Recreando la API de TS con las direcciones reales' -ForegroundColor Cyan
  & (Join-Path $PSScriptRoot 'levantar.ps1') | Out-Null
  Write-Host 'Listo. Prueba con .\integracion\recorrido-paciente.ps1'
}
exit $fallas
