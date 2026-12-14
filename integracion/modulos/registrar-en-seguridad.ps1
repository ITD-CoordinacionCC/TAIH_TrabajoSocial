# Registra en Seguridad (real, local) los módulos que piden tokens de servicio y la cuenta de prueba de Quirófano.
# Los secretos se guardan en <Modulos>\secretos-integracion.env y en integracion\.env; nunca se imprimen.
# Se puede repetir: lo que ya tiene un secreto que sirve se deja igual. Con -Rotar se cambian todos.
param(
  [string]$Modulos = (Join-Path $PSScriptRoot '..\..\..\TAIH_Modulos'),
  [string]$Url = 'http://localhost:5089',
  [switch]$Rotar
)
$ErrorActionPreference = 'Stop'
$Modulos = (Resolve-Path $Modulos).Path

function Leer-Env([string]$archivo, [string]$clave) {
  if (-not (Test-Path $archivo)) { return '' }
  $l = Get-Content $archivo | Where-Object { $_ -like "$clave=*" } | Select-Object -First 1
  if ($l) { $l.Substring($clave.Length + 1) }
}
function Poner-Env([string]$archivo, [string]$clave, [string]$valor) {
  $lineas = @(); if (Test-Path $archivo) { $lineas = @(Get-Content $archivo | Where-Object { $_ -notlike "$clave=*" }) }
  [IO.File]::WriteAllLines($archivo, [string[]]($lineas + "$clave=$valor"), (New-Object Text.UTF8Encoding $false))
}
function Llamar([string]$ruta, $cuerpo, $cab = @{}) {
  $p = @{ Uri = "$Url$ruta"; Method = 'POST'; Headers = $cab; ContentType = 'application/json'; TimeoutSec = 20 }
  if ($null -ne $cuerpo) { $p.Body = [Text.Encoding]::UTF8.GetBytes(($cuerpo | ConvertTo-Json -Depth 5)) }
  Invoke-RestMethod @p
}

$envSeg = Join-Path $Modulos 'TAIH_Seguridad\.env'
$login = Llamar '/api/auth/login' @{ nombreUsuario = (Leer-Env $envSeg 'BOOTSTRAP_ADMIN_USUARIO'); password = (Leer-Env $envSeg 'BOOTSTRAP_ADMIN_PASSWORD') }
$cab = @{ Authorization = "Bearer $($login.data.attributes.accessToken)" }

$clientes = @(
  @{ id = 'ts-backend';  nombre = 'Trabajo Social';        modulo = 'TS'  }
  @{ id = 'expediente';  nombre = 'Expediente Clinico';    modulo = 'EXP' }
  @{ id = 'piso';        nombre = 'Piso Hospitalario';     modulo = 'HOS' }
  @{ id = 'far-backend'; nombre = 'Farmacia';              modulo = 'FAR' }
  @{ id = 'urg-web';     nombre = 'Urgencias';             modulo = 'URG' }
  @{ id = 'ce-backend';  nombre = 'Consulta Externa';      modulo = 'CE'  }
  @{ id = 'qx-web';      nombre = 'Quirofano';             modulo = 'QX'; pagina = 'http://localhost:5207' }   # su pantalla entra por SSO
)
$salida = Join-Path $Modulos 'secretos-integracion.env'
function Estado($e) { if ($e.Exception.Response) { [int]$e.Exception.Response.StatusCode } else { 0 } }
function Probar-Token([string]$id, [string]$secreto) {
  if (-not $secreto) { return $false }
  try { [bool](Invoke-RestMethod "$Url/connect/token" -Method Post -TimeoutSec 20 -Body @{ grant_type = 'client_credentials'; client_id = $id; client_secret = $secreto }).access_token } catch { $false }
}
$fallas = 0
foreach ($c in $clientes) {
  $clave = $c.id.ToUpper().Replace('-', '_') + '_SECRET'
  $secreto = Leer-Env $salida $clave
  $que = 'ya estaba'
  if ($Rotar -or -not (Probar-Token $c.id $secreto)) {
    $app = @{ clientId = $c.id; nombre = $c.nombre; modulo = $c.modulo; tipo = 'CONFIDENCIAL'
      permiteClientCredentials = $true; permiteAuthorizationCode = $false; urisRetorno = @(); urisCierreSesion = @(); urlInicio = $null }
    if ($c.pagina) {
      $app.permiteAuthorizationCode = $true; $app.urlInicio = "$($c.pagina)/"
      $app.urisRetorno = @("$($c.pagina)/signin-oidc"); $app.urisCierreSesion = @("$($c.pagina)/signout-callback-oidc")
    }
    try { $r = Llamar '/api/aplicaciones' $app $cab; $que = 'registrado' }
    catch {
      if ((Estado $_) -ne 409) { Write-Host "[FALLA] $($c.id): $(Estado $_) $($_.ErrorDetails.Message)" -ForegroundColor Red; $fallas++; continue }
      $r = Llamar "/api/aplicaciones/$($c.id)/secreto" $null $cab; $que = 'secreto rotado'
    }
    $secreto = $r.data.clientSecret
    Poner-Env $salida $clave $secreto
  }
  if ($c.id -eq 'ts-backend') { Poner-Env (Join-Path $PSScriptRoot '..\.env') 'TS_CLIENT_SECRET' $secreto }
  if ($c.id -eq 'expediente' -and (Test-Path (Join-Path $Modulos 'TAIH_ExpedienteClinico'))) { Poner-Env (Join-Path $Modulos 'TAIH_ExpedienteClinico\.env') 'SEG_CLIENT_SECRET' $secreto }
  if (Probar-Token $c.id $secreto) { Write-Host "[OK] $($c.id) ($($c.modulo)): $que, Seguridad le da token" }
  else { Write-Host "[FALLA] $($c.id): Seguridad no acepta su secreto" -ForegroundColor Red; $fallas++ }
}

# Quirófano ya no da tokens propios: su personal son usuarios de Seguridad con roles QX_*.
# Esta cuenta es de prueba; si TS ya está arriba, su personalUuid es el del médico de ejemplo de TS.
$usuario = 'qx.prueba'
$roles = [ordered]@{ JEFE = 'Jefe de quirofano'; CIRUJANO = 'Cirujano'; ANESTESIOLOGO = 'Anestesiologo'; ENFERMERIA = 'Enfermeria quirurgica' }
$medico = try { @((Invoke-RestMethod 'http://localhost:5080/api/personal?rol=MEDICO' -TimeoutSec 10).data)[0].attributes.personalUuid } catch { '' }
if (-not $medico) { $medico = [guid]::NewGuid().ToString() }
$pass = Leer-Env $salida 'QX_PRUEBA_PASSWORD'
if (-not $pass) {
  foreach ($rol in $roles.Keys) {
    try { $null = Llamar '/api/roles' @{ modulo = 'QX'; codigo = $rol; nombre = $roles[$rol] } $cab } catch { if ((Estado $_) -ne 409) { throw } }
  }
  $b = New-Object byte[] 18; $g = [Security.Cryptography.RandomNumberGenerator]::Create(); $g.GetBytes($b); $g.Dispose()
  $pass = [Convert]::ToBase64String($b).Replace('+', 'x').Replace('/', 'y')
  try {
    $null = Llamar '/api/usuarios' @{ personalUuid = $medico; nombreUsuario = $usuario; password = $pass
      roles = @($roles.Keys | ForEach-Object { @{ modulo = 'QX'; codigo = $_ } }) } $cab
    Poner-Env $salida 'QX_PRUEBA_PASSWORD' $pass
  } catch {
    if ((Estado $_) -ne 409) { throw }
    Write-Host "[FALLA] $usuario ya existe en Seguridad, pero su contrasena no esta en $salida (QX_PRUEBA_PASSWORD)" -ForegroundColor Red; $fallas++
  }
}
if (Leer-Env $salida 'QX_PRUEBA_PASSWORD') { Write-Host "[OK] usuario $usuario (Quirofano)" }
if ($fallas) { throw "$fallas registro(s) con problema en Seguridad" }
