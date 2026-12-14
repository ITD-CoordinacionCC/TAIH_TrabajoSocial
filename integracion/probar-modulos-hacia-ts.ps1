# Los módulos REALES llaman a Trabajo Social. Cada prueba dispara un endpoint del otro equipo que por
# dentro consulta a TS, y confirma en la bitácora de TS que la llamada llegó de verdad.
# Antes: .\integracion\recorrido-paciente.ps1 (crea al paciente).
param([string]$Modulos = (Join-Path $PSScriptRoot '..\..\TAIH_Modulos'))
$Modulos = (Resolve-Path $Modulos -ErrorAction Stop).Path
$curp = 'PEIN900515HDGRNN08'
$script:fallas = 0

function Leer([string]$archivo, [string]$clave) {
  $l = Get-Content $archivo -Encoding UTF8 | Where-Object { $_ -like "$clave=*" } | Select-Object -First 1
  if ($l) { $l.Substring($clave.Length + 1) } else { '' }
}
function Pedir([string]$m, [string]$url, $token, $cuerpo, $sesion) {
  $p = @{ Uri = $url; Method = $m; UseBasicParsing = $true; TimeoutSec = 25; Headers = @{} }
  if ($token) { $p.Headers.Authorization = "Bearer $token" }
  if ($sesion) { $p.WebSession = $sesion }
  if ($cuerpo -is [string]) { $p.Body = $cuerpo; $p.ContentType = 'application/x-www-form-urlencoded' }
  elseif ($null -ne $cuerpo) { $p.Body = [Text.Encoding]::UTF8.GetBytes(($cuerpo | ConvertTo-Json -Depth 8)); $p.ContentType = 'application/json; charset=utf-8' }
  try { $r = Invoke-WebRequest @p; $c = [int]$r.StatusCode; $t = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) }
  catch {
    $c = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }; $t = "$($_.ErrorDetails.Message)"
    if (-not $t -and $_.Exception.Response) { $st = $_.Exception.Response.GetResponseStream(); if ($st.CanSeek) { $st.Position = 0 }; $t = (New-Object IO.StreamReader $st).ReadToEnd() }
  }
  $j = $null; try { $j = $t | ConvertFrom-Json } catch { }
  @{ codigo = $c; json = $j; texto = $t }
}
function Paso([string]$que, [bool]$bien, [string]$detalle) {
  if (-not $bien) { $script:fallas++ }
  if ($detalle.Length -gt 260) { $detalle = $detalle.Substring(0, 260) }
  Write-Host ("{0} {1,-46} {2}" -f $(if ($bien) { '[OK]   ' } else { '[FALLA]' }), $que, $detalle) -ForegroundColor $(if ($bien) { 'Green' } else { 'Red' })
}

# La prueba es la bitacora del otro modulo: ahi queda la peticion HTTP que le hizo a TS.
function Llamo-A-TS([string[]]$contenedores) {
  Start-Sleep 1
  foreach ($c in $contenedores) { if (docker logs $c --since 20s 2>&1 | ForEach-Object { "$_" } | Select-String 'host.docker.internal:5080') { return $true } }
  $false
}

# El hospitalizado que tambien esta en el padron de TS.
$uuid = (Pedir GET "http://localhost:5106/api/hospitalizaciones").json.data.attributes | Where-Object { (Pedir GET "http://localhost:5080/api/trabajo-social/pacientes/$($_.pacienteUuid)/derechohabiencia").codigo -eq 200 } | Select-Object -First 1
if (-not $uuid) { Write-Host 'Primero corre .\integracion\recorrido-paciente.ps1'; exit 1 }
$folioHos = $uuid.folioHospitalizacion; $uuid = $uuid.pacienteUuid

# Consulta Externa busca por CURP en el padrón de TS.
$rec = ((Leer (Join-Path $Modulos 'TAIH_ConsultaExterna\.env') 'USUARIOS_INICIALES') -split ';' | Where-Object { $_ -like 'recepcion.demo|*' }) -split '\|'
$tk = (Pedir POST 'http://localhost:5180/api/auth/token' $null @{ usuario = $rec[0]; contrasena = $rec[3] }).json.data.attributes.token
$r = Pedir GET "http://localhost:5180/api/interna/pacientes?curp=$curp" $tk
Paso 'Consulta Externa -> TS (paciente por CURP)' ($r.codigo -eq 200) "$($r.codigo) $(if ($r.codigo -ne 200) { $r.texto })"

# Piso pide una intervención de Trabajo Social.
$r = Pedir POST "http://localhost:5106/api/hospitalizaciones/$folioHos/solicitudes-trabajo-social" $null @{ data = @{ type = 'solicitudTrabajoSocial'; attributes = @{
  tipoIntervencion = 'SEGUIMIENTO_ALTA'; motivo = 'PRUEBA INTEGRACION desde Piso'; prioridad = 'NORMAL' } } }
$a = $r.json.data.attributes
Paso 'Piso -> TS (solicitud de intervencion)' ($r.codigo -eq 201 -and $r.texto -match 'ENVIADA') "$($r.codigo) $($r.texto)"

# Farmacia valida el derecho del paciente.
$tf = (Pedir POST 'http://localhost:5109/api/auth/token' $null "client_id=farmacia&client_secret=local").json.data.attributes.accessToken
$r = Pedir POST 'http://localhost:5109/api/derechos/validar' $tf @{ data = @{ type = 'derecho'; attributes = @{ pacienteUuid = $uuid } } }
Paso 'Farmacia -> TS (derechohabiencia)' ($r.codigo -eq 200 -and $r.json.data.attributes.vigente) "$($r.codigo) $($r.texto)"

# Urgencias valida la derechohabiencia con su usuario de prueba de recepción.
$login = Invoke-WebRequest 'http://localhost:5111/Login' -UseBasicParsing -SessionVariable s
$anti = [regex]::Match($login.Content, '__RequestVerificationToken"[^>]*value="([^"]+)"').Groups[1].Value
$rol = [regex]::Match($login.Content, 'name="rol" value="([^"]+)"').Groups[1].Value   # el primero es Recepcion
$null = Pedir POST 'http://localhost:5111/Login?handler=Desarrollo' $null "rol=$rol&__RequestVerificationToken=$([uri]::EscapeDataString($anti))" $s
$pag = Invoke-WebRequest 'http://localhost:5111/Recepcion/Registrar' -UseBasicParsing -WebSession $s
$anti = [regex]::Match($pag.Content, '__RequestVerificationToken"[^>]*value="([^"]+)"').Groups[1].Value
$form = "Ingreso.PacienteUuid=$uuid&Ingreso.MotivoConsulta=PRUEBA+INTEGRACION&Ingreso.FormaLlegada=PropioPie&Ingreso.TipoDerechohabiente=Trabajador&Ingreso.ResponsableNombre=Familiar+Prueba&Ingreso.ResponsableTelefono=6180000000&Ingreso.ResponsableParentesco=HERMANO&__RequestVerificationToken=$([uri]::EscapeDataString($anti))"
$r = Pedir POST 'http://localhost:5111/Recepcion/Registrar?handler=Ingreso' $null $form $s
Paso 'Urgencias -> TS (ingreso desde su pantalla)' (Llamo-A-TS 'urgencias-api1','urgencias-api2','urgencias-api3') "pagina $($r.codigo)"

# Quirófano asigna a un médico del personal de TS a la cirugía.
$secretos = Join-Path $Modulos 'secretos-integracion.env'
$tj = (Pedir POST 'http://localhost:5089/api/auth/login' $null @{ nombreUsuario = 'qx.prueba'; password = (Leer $secretos 'QX_PRUEBA_PASSWORD') }).json.data.attributes.accessToken
$tts = (Pedir POST 'http://localhost:5089/connect/token' $null "grant_type=client_credentials&client_id=ts-backend&client_secret=$(Leer $secretos 'TS_BACKEND_SECRET')").json.access_token
$cx = @((Pedir GET "http://localhost:5107/api/externa/v1/cirugias?fecha=$(Get-Date -Format 'yyyy-MM-dd')" $tts).json.data.attributes | Where-Object { $_.pacienteUuid -eq $uuid })[0].folioCirugia
$medico = @((Pedir GET 'http://localhost:5080/api/personal?rol=MEDICO').json.data)[0].attributes.personalUuid   # cambia en cada instalación
$r = Pedir POST "http://localhost:5107/api/interna/cirugias/$cx/equipo" $tj @{ data = @{ type = 'integranteEquipo'; attributes = @{ personalUuid = $medico; rol = 'CIRUJANO' } } }
$yaEstaba = $r.codigo -eq 409 -and $r.texto -match 'INTEGRANTE_DUPLICADO'   # lo asigno una corrida anterior
Paso 'Quirofano -> TS (personal del equipo)' ($yaEstaba -or ($r.codigo -eq 201 -and (Llamo-A-TS 'quirofano-api-1'))) "$($r.codigo) $(if ($yaEstaba) { 'ya estaba asignado' } else { $r.texto })"

Write-Host "`nLlamadas a TS anotadas en la bitacora de cada modulo:"
foreach ($c in 'consultaexterna-api-1','taih-modulos-piso-api-1','taih-modulos-farmacia-api-1','urgencias-api1','urgencias-api2','urgencias-api3', 'quirofano-api-1') {
  docker logs $c --since 2m 2>&1 | ForEach-Object { "$_" } | Select-String '(GET|POST) (http://host.docker.internal:5080\S*)' | ForEach-Object { "  $c  $($_.Matches[0].Value)" } | Select-Object -Unique
}
exit $script:fallas
