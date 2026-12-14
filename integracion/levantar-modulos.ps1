# Levanta los módulos REALES de los demás equipos (clonados en ..\TAIH_Modulos) y apunta TS a ellos.
#   .\integracion\levantar-modulos.ps1                       los que consume TS
#   .\integracion\levantar-modulos.ps1 -Modulo piso,almacen  solo esos
#   .\integracion\levantar-modulos.ps1 -Modulo farmacia      los que le piden datos a TS también se pueden
#   .\integracion\levantar-modulos.ps1 -Modulo farmacia -Bajar   detiene sin borrar datos
# No modifica el código de nadie: solo crea .env locales (ignorados por git) con claves al azar.
# Orden: clonar-modulos.ps1, TS (.\integracion\levantar.ps1 e inicializar-bd.ps1), luego este.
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
$envCe = Join-Path $Modulos 'TAIH_ConsultaExterna\.env'
$secretos = Join-Path $Modulos 'secretos-integracion.env'

$pasos = @{
  'seguridad' = {
    $d = Join-Path $Modulos 'TAIH_Seguridad'
    $pem = "$d\secretos\jwt-privada.pem"
    if (-not (Test-Path $pem)) {   # la llave con la que Seguridad firma; openssl viene con Git
      $null = New-Item -ItemType Directory -Force "$d\secretos"
      $openssl = Join-Path ("$(& git --exec-path)" -replace '[\\/]mingw64[\\/].*$', '') 'usr\bin\openssl.exe'
      if (-not (Test-Path $openssl)) { throw "No encontre openssl (viene con Git para Windows) en $openssl" }
      & $openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out $pem 2>$null
      if (-not (Test-Path $pem)) { throw "openssl no pudo crear $pem" }
      Write-Host "  creada $pem"
    }
    Crear-Env "$d\.env" @("POSTGRES_PASSWORD=$(Clave)", "REPLICACION_PASSWORD=$(Clave)", "APP_DB_PASSWORD=$(Clave)",
      'BOOTSTRAP_ADMIN_USUARIO=admin.seg', 'BOOTSTRAP_ADMIN_PERSONAL_UUID=9c411fec-10ea-4288-8ea4-f578683085cd', "BOOTSTRAP_ADMIN_PASSWORD=$(Clave 16)aA1#")
    Compose @('-f', "$d\docker-compose.yml", '-f', "$ajustes\seguridad.yml")
    if (-not $Bajar) {
      Esperar 'http://localhost:5089/.well-known/jwks.json'
      & (Join-Path $ajustes 'registrar-en-seguridad.ps1') -Modulos $Modulos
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
      # Una base creada con una versión anterior no recibe sola los scripts nuevos.
      Actualizar-Bd 'consultaexterna-db-principal-1' (Leer $envCe 'POSTGRES_USER') (Leer $envCe 'POSTGRES_DB') "SELECT to_regclass('solicitudes_cita') IS NULL" "$d\database\scripts\020-solicitudes-cita.sql"
      $cuenta = ((Leer $envCe 'USUARIOS_INICIALES') -split ';' | Where-Object { $_ -like 'ts.servicio|*' }) -split '\|'
      Poner $envTs 'TS_URL_CONSULTA_EXTERNA' "${h}:5180"
      Poner $envTs 'TS_CE_USUARIO' $cuenta[0]; Poner $envTs 'TS_CE_CONTRASENA' $cuenta[3]
    }
  }
  'quirofano' = {
    $d = Join-Path $Modulos 'TAIH_Quirofano'
    Crear-Env "$d\.env" @('QX_WEB_COOKIE_SOLO_HTTPS=false', 'QX_DB_USUARIO=qx_admin', "QX_DB_PASSWORD=$(Clave)", 'REPLICACION_USUARIO=qx_repl', "REPLICACION_PASSWORD=$(Clave)",
      'QX_DB_API_USUARIO=qx_api', "QX_DB_API_PASSWORD=$(Clave)", "QX_URL_TRABAJO_SOCIAL=${h}:5080", "QX_URL_EXPEDIENTE=${h}:5104", "QX_URL_ALMACEN=${h}:5110",
      "QX_URL_PISO=${h}:5106", "QX_URL_FARMACIA=${h}:5109", "QX_URL_BANCO_SANGRE=${h}:5108", "QX_URL_IMAGENOLOGIA=${h}:5027")
    # Desde el 12/dic/2026 Quirófano no da tokens (se quitó POST /api/auth/token): solo acepta los de Seguridad.
    # Se escribe siempre, para que también sirva en un .env hecho con la versión anterior.
    if (-not $Bajar) {
      if (-not (Test-Path "$d\Quirofano.Api.Domain\Constantes\ContratoSeguridad.cs")) { throw 'tu copia de TAIH_Quirofano es anterior al cambio de tokens: corre .\integracion\clonar-modulos.ps1' }
      $qx = Leer $secretos 'QX_WEB_SECRET'
      if (-not $qx) { throw 'falta registrar Quirofano en Seguridad: corre primero .\integracion\levantar-modulos.ps1 -Modulo seguridad' }
      Poner "$d\.env" 'QX_SEGURIDAD_URL' "${h}:5089"; Poner "$d\.env" 'QX_SEGURIDAD_CLIENT_ID' 'qx-web'
      Poner "$d\.env" 'QX_SEGURIDAD_CLIENT_SECRET' $qx; Poner "$d\.env" 'QX_SEGURIDAD_REQUIERE_HTTPS' 'false'
    }
    Publicar $d @('Quirofano.Api', 'Quirofano.Web')
    Push-Location $d; try { Compose @() } finally { Pop-Location }
    if (-not $Bajar) {
      $bd = @('quirofano-db-principal-1', (Leer "$d\.env" 'QX_DB_USUARIO'), $(if ($n = Leer "$d\.env" 'QX_DB_NOMBRE') { $n } else { 'quirofano' }))
      Actualizar-Bd @bd "SELECT to_regclass('cuentas') IS NOT NULL" "$d\database\scripts\023_estandar_seguridad.sql"
      Actualizar-Bd @bd "SELECT NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='requisiciones_almacen' AND column_name='borrador_id')" "$d\database\scripts\024_almacen_solicitudes_insumos.sql"
      Poner $envTs 'TS_URL_QUIROFANO' "${h}:5107"
    }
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
    if (-not $Bajar) { & git -C $d submodule update --init externos/TAIH_Seguridad }   # la usa su Dockerfile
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
    # Su red fija (172.30.x) cae en el rango que Docker reparte solo y puede estar ocupada.
    Poner "$d\.env" 'IMAGENOLOGIA_DOCKER_SUBNET' '10.230.27.0/24'; Poner "$d\.env" 'NGINX_PROXY_IP' '10.230.27.254'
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
function Esperar([string]$url, [int]$segundos = 120) {
  $fin = (Get-Date).AddSeconds($segundos)
  do { try { $null = Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 5; return } catch { Start-Sleep 2 } } until ((Get-Date) -gt $fin)
  throw "no respondio $url en $segundos s"
}
# Aplica $archivo (en una transacción) solo si la consulta $falta responde que hace falta.
function Actualizar-Bd([string]$contenedor, [string]$usuario, [string]$bd, [string]$falta, [string]$archivo) {
  $r = "$(& docker exec $contenedor psql -U $usuario -d $bd -tAc $falta)".Trim()
  if ($LASTEXITCODE -ne 0) { throw "no pude consultar la base de $contenedor" }
  if ($r -ne 't') { return }
  & docker cp $archivo "${contenedor}:/tmp/m.sql" 2>$null | Out-Null
  & docker exec $contenedor psql -U $usuario -d $bd -v ON_ERROR_STOP=1 -q --single-transaction -f /tmp/m.sql | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "fallo $(Split-Path $archivo -Leaf)" }
  Write-Host "  base actualizada: $(Split-Path $archivo -Leaf)"
}
# En una base nueva el compose de Almacén ya aplica sus migraciones; en una creada antes solo se agregan las
# que le faltan. Los datos de préstamo para TS no los carga nadie: se cargan aquí.
function Migrar-Almacen([string]$d) {
  $bd = @('taih-almacen-principal-1', 'almacen_admin', 'hsp_almacen')
  $mig = "$d\TAIH_Almacen.Api.Infraestructura\PostgreSql\Migraciones"
  if ("$(& docker exec $bd[0] psql -U $bd[1] -d $bd[2] -tAc "SELECT to_regclass('almacen.solicitud_equipo') IS NULL")".Trim() -eq 't') {
    throw 'la base de Almacen es de una version muy anterior. Si no te importan sus datos: docker compose -p taih-almacen down -v, y vuelve a correr este paso'
  }
  Actualizar-Bd @bd "SELECT NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='requisicion_compra' AND column_name='operacion_reabasto')" "$mig\027_reabasto_partidas.sql"
  Actualizar-Bd @bd "SELECT NOT EXISTS (SELECT 1 FROM almacen.articulo WHERE clave='ALM-EQ-SILLA-TS')" "$d\infra\postgres\v2\datos-prueba-prestamo-ts.sql"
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
