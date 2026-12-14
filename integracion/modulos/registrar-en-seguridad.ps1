# Registra en Seguridad (real, local) los módulos que piden tokens de servicio.
# Los secretos se guardan en <Modulos>\secretos-integracion.env y en integracion\.env; nunca se imprimen.
# Volver a correrlo rota los secretos (Seguridad solo los muestra una vez).
param(
  [string]$Modulos = (Join-Path $PSScriptRoot '..\..\..\TAIH_Modulos'),
  [string]$Url = 'http://localhost:5089'
)
$ErrorActionPreference = 'Stop'
$Modulos = (Resolve-Path $Modulos).Path

function Leer-Env([string]$archivo, [string]$clave) {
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
)
$salida = Join-Path $Modulos 'secretos-integracion.env'
foreach ($c in $clientes) {
  try {
    $r = Llamar '/api/aplicaciones' @{ clientId = $c.id; nombre = $c.nombre; modulo = $c.modulo; tipo = 'CONFIDENCIAL'
      permiteClientCredentials = $true; permiteAuthorizationCode = $false; urisRetorno = @(); urisCierreSesion = @(); urlInicio = $null } $cab
    $que = 'registrado'
  } catch {
    $codigo = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
    if ($codigo -ne 409) { Write-Host "[FALLA] $($c.id): $codigo $($_.ErrorDetails.Message)" -ForegroundColor Red; continue }
    $r = Llamar "/api/aplicaciones/$($c.id)/secreto" $null $cab
    $que = 'secreto rotado'
  }
  Poner-Env $salida ($c.id.ToUpper().Replace('-', '_') + '_SECRET') $r.data.clientSecret
  if ($c.id -eq 'ts-backend') { Poner-Env (Join-Path $PSScriptRoot '..\.env') 'TS_CLIENT_SECRET' $r.data.clientSecret }
  if ($c.id -eq 'expediente') { Poner-Env (Join-Path $Modulos 'TAIH_ExpedienteClinico\.env') 'SEG_CLIENT_SECRET' $r.data.clientSecret }

  # Comprobar que el secreto sirve para pedir un token.
  $t = Invoke-RestMethod "$Url/connect/token" -Method Post -TimeoutSec 20 -Body @{ grant_type = 'client_credentials'; client_id = $c.id; client_secret = $r.data.clientSecret }
  Write-Host "[OK] $($c.id) ($($c.modulo)): $que, token de $($t.expires_in) s"
}
