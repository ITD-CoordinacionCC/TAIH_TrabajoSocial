# Recorrido de UN paciente ficticio por los módulos REALES, usando la API de cada equipo.
# Después TS lo consulta en todos. Requiere .\integracion\levantar-modulos.ps1.
# Se puede repetir: cada alta es idempotente o se salta si ya existe.
param([string]$Modulos = (Join-Path $PSScriptRoot '..\..\TAIH_Modulos'))
$Modulos = (Resolve-Path $Modulos -ErrorAction Stop).Path
$secretos = Join-Path $Modulos 'secretos-integracion.env'
$script:fallas = 0

function Leer([string]$archivo, [string]$clave) {
  $l = Get-Content $archivo -Encoding UTF8 | Where-Object { $_ -like "$clave=*" } | Select-Object -First 1
  if ($l) { $l.Substring($clave.Length + 1) } else { '' }
}
# Devuelve @{ codigo; json }. $cuerpo: hashtable -> JSON, texto -> formulario.
function Pedir([string]$m, [string]$url, $token, $cuerpo) {
  $p = @{ Uri = $url; Method = $m; UseBasicParsing = $true; TimeoutSec = 25; Headers = @{} }
  if ($token) { $p.Headers.Authorization = "Bearer $token" }
  if ($cuerpo -is [string]) { $p.Body = $cuerpo; $p.ContentType = 'application/x-www-form-urlencoded' }
  elseif ($null -ne $cuerpo) { $p.Body = [Text.Encoding]::UTF8.GetBytes(($cuerpo | ConvertTo-Json -Depth 8)); $p.ContentType = 'application/json; charset=utf-8' }
  try { $r = Invoke-WebRequest @p; $c = [int]$r.StatusCode; $t = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) }
  catch { $c = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }; $t = "$($_.ErrorDetails.Message)"
    if (-not $t -and $_.Exception.Response) { $st = $_.Exception.Response.GetResponseStream(); if ($st.CanSeek) { $st.Position = 0 }; $t = (New-Object IO.StreamReader $st).ReadToEnd() } }
  $j = $null; try { $j = $t | ConvertFrom-Json } catch { }
  @{ codigo = $c; json = $j; texto = $t }
}
function Paso([string]$que, [bool]$bien, [string]$detalle) {
  if (-not $bien) { $script:fallas++ }
  Write-Host ("{0} {1,-46} {2}" -f $(if ($bien) { '[OK]   ' } else { '[FALLA]' }), $que, $detalle) -ForegroundColor $(if ($bien) { 'Green' } else { 'Red' })
}
function Servicio([string]$cliente, [string]$clave) {
  (Pedir POST 'http://localhost:5089/connect/token' $null "grant_type=client_credentials&client_id=$cliente&client_secret=$(Leer $secretos $clave)").json.access_token
}

# 1. Expediente abre el expediente (lo pide Urgencias) y genera el UUID que usan todos.
$curp = 'PEIN900515HDGRNN08'
$urg = Servicio 'urg-web' 'URG_WEB_SECRET'
$r = Pedir POST 'http://localhost:5104/api/pacientes' $urg @{ data = @{ type = 'paciente'; attributes = @{
  moduloOrigen = 'URG'; folioReferencia = 'URG-INTEGRACION-0001'; nombre = 'Integracion'; apellidoPaterno = 'Perez'; apellidoMaterno = 'Prueba'
  curp = $curp; fechaNacimiento = '1990-05-15'; sexo = 'M' } } }
$uuid = $r.json.data.attributes.pacienteUuid
Paso 'Expediente: abrir expediente' ([bool]$uuid) "$($r.codigo) $(if ($uuid) { $uuid } else { $r.texto })"
if (-not $uuid) { exit 1 }

# 2. TS registra la derechohabiencia de ese paciente (su BD no tiene alta por API).
$sa = [regex]::Match([IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\db\replica-setup\docker-compose.yml')), 'SA_PASSWORD[=:]\s*"?([^"\r\n]+)').Groups[1].Value.Trim()
$sql = @"
SET NOCOUNT ON;
UPDATE dbo.paciente_paciente SET uuid_expediente='$uuid' WHERE curp='$curp' AND uuid_expediente<>'$uuid';
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente=2101)
  INSERT INTO dbo.paciente_paciente (id_paciente, uuid_expediente, nombre, curp, fecha_nacimiento, sexo)
  VALUES (2101, '$uuid', 'Integracion Perez Prueba', '$curp', '1990-05-15', 'M');
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_derechohabiencia WHERE id_paciente=2101)
  INSERT INTO dbo.paciente_derechohabiencia (id_paciente, institucion, numero_afiliacion, estado, tipo, vigente_hasta, clinica_adscripcion)
  VALUES (2101, 'ISSSTE', '21010000001', 'Vigente', 'TITULAR', '2027-12-31', 'UMF 01');
"@
$o = docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $sa -C -b -I -d TAIH_TrabajoSocial -Q $sql
Paso 'TS: registrar derechohabiencia' ($LASTEXITCODE -eq 0) "$o"
$fin = (Get-Date).AddSeconds(40)
do { Start-Sleep 2; $d = Pedir GET "http://localhost:5080/api/trabajo-social/pacientes/$uuid/derechohabiencia" } until ($d.codigo -eq 200 -or (Get-Date) -gt $fin)
Paso 'TS: la replica ya lo tiene' ($d.codigo -eq 200) "$($d.codigo) $($d.json.data.attributes.estado)"

# El médico es uno del personal de TS; su UUID cambia en cada instalación.
$medico = @((Pedir GET 'http://localhost:5080/api/personal?rol=MEDICO').json.data)[0].attributes.personalUuid
Paso 'TS: hay un medico en el personal' ([bool]$medico) ''

# 3. Piso: pedir cama, asignarla e ingresar.
$ub = Pedir GET "http://localhost:5106/api/hospitalizaciones?pacienteUuid=$uuid"
if (@($ub.json.data.attributes).Count -eq 0) {
  $piso = 'http://localhost:5106/api/reservas-cama'
  $r = Pedir POST $piso $null @{ data = @{ type = 'reservaCama'; attributes = @{
    moduloOrigen = 'URG'; claveOrigen = [guid]::NewGuid().ToString(); folioReferencia = "URG-CAMA-$(Get-Date -Format HHmmss)"; pacienteUuid = $uuid
    servicio = 'HOSPITALIZACION'; fechaIngresoEstimada = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'); motivo = 'PRUEBA INTEGRACION'; diagnosticoIngreso = 'PRUEBA'; prioridad = 'NORMAL' } } }
  $folio = $r.json.data.attributes.folioReserva
  $libre = @((Pedir GET 'http://localhost:5106/api/camas').json.data.attributes | Where-Object { $_.estado -eq 'LIBRE' })[0].cama
  if ($folio -and $r.json.data.attributes.estado -eq 'SOLICITADA') {
    $a = Pedir POST "$piso/$folio/asignacion" $null @{ data = @{ type = 'asignacion'; attributes = @{ cama = $libre } } }
    if ($a.codigo -ge 400) { Write-Host "        asignacion: $($a.codigo) $($a.texto)" }
  }
  $r2 = Pedir POST "$piso/$folio/ingreso" $null $null
  Paso 'Piso: reservar cama e ingresar' ($r2.codigo -eq 201) "$($r.codigo)/$($r2.codigo) $folio $(if ($r2.codigo -ne 201) { $r.texto + $r2.texto })"
} else { Paso 'Piso: ya estaba hospitalizado' $true '' }

# 4. Consulta Externa: recepcion busca al paciente POR CURP (CE se lo pregunta a TS) y agenda.
$envCe = Join-Path $Modulos 'TAIH_ConsultaExterna\.env'
$rec = ((Leer $envCe 'USUARIOS_INICIALES') -split ';' | Where-Object { $_ -like 'recepcion.demo|*' }) -split '\|'
$tk = (Pedir POST 'http://localhost:5180/api/auth/token' $null @{ usuario = $rec[0]; contrasena = $rec[3] }).json.data.attributes.token
$b = Pedir GET "http://localhost:5180/api/interna/pacientes?curp=$curp" $tk
Paso 'CE -> TS: buscar paciente por CURP' ($b.codigo -eq 200) "$($b.codigo) $(if ($b.codigo -ne 200) { $b.texto } else { $b.json.data.attributes.nombre })"
if ($b.codigo -eq 200) {
  $citas = Pedir GET "http://localhost:5180/api/interna/citas?clavePaciente=$uuid" $tk
  if (@($citas.json.data).Count -eq 0) {
    $esp = (Pedir GET 'http://localhost:5180/api/interna/especialidades' $tk).json.data | Where-Object { $_.attributes.nombre -eq 'Medicina General' } | Select-Object -First 1
    $libre = $null
    foreach ($n in 1..7) {
      $f = (Get-Date).AddDays($n).ToString('yyyy-MM-dd')
      $libre = @((Pedir GET "http://localhost:5180/api/interna/espacios?claveEspecialidad=$($esp.attributes.clave)&fecha=$f" $tk).json.data)[0]
      if ($libre) { break }
    }
    $c = Pedir POST 'http://localhost:5180/api/interna/citas' $tk @{ clavePaciente = $uuid; claveEspacio = $libre.attributes.clave; motivo = 'PRUEBA INTEGRACION' }
    Paso 'CE: agendar cita' ($c.codigo -eq 201) "$($c.codigo) $f $(if ($c.codigo -ne 201) { $c.texto })"
  } else { Paso 'CE: la cita ya existia' $true '' }
}

# 5. Quirofano: CE solicita la cirugia y un cirujano la programa para hoy. Los tokens los da Seguridad.
$qx = 'http://localhost:5107'
$hoy = Get-Date -Format 'yyyy-MM-dd'
$prog = Pedir GET "$qx/api/externa/v1/cirugias?fecha=$hoy" (Servicio 'ts-backend' 'TS_BACKEND_SECRET')
Paso 'Quirofano acepta el token de TS' ($prog.codigo -eq 200) "$($prog.codigo) $(if ($prog.codigo -ne 200) { $prog.texto })"
if (-not (@($prog.json.data.attributes) | Where-Object { $_.pacienteUuid -eq $uuid })) {
  $tce = Servicio 'ce-backend' 'CE_BACKEND_SECRET'
  $tje = (Pedir POST 'http://localhost:5089/api/auth/login' $null @{ nombreUsuario = 'qx.prueba'; password = (Leer $secretos 'QX_PRUEBA_PASSWORD') }).json.data.attributes.accessToken
  $s = Pedir POST "$qx/api/externa/v1/solicitudes-cirugia" $tce @{ data = @{ type = 'solicitudCirugia'; attributes = @{
    moduloOrigen = 'CE'; folioReferencia = "CE-INTEG-$(Get-Date -Format HHmmss)"; claveOrigen = [guid]::NewGuid().ToString(); pacienteUuid = $uuid
    medicoSolicitanteUuid = $medico; claveProcedimiento = 'PRC-002'; diagnostico = 'PRUEBA INTEGRACION'; cie10 = 'K80.2'
    tipoCirugia = 'ELECTIVA'; edadPaciente = 36; pacienteEmbarazada = $false; requiereSangre = $false } } }
  $fs = $s.json.data.attributes.folioSolicitud
  $hora = (Get-Date).AddHours(2); if ($hora.Date -ne (Get-Date).Date) { $hora = Get-Date -Hour 23 -Minute 30 -Second 0 }
  $g = Pedir POST "$qx/api/interna/solicitudes-cirugia/$fs/programacion" $tje @{ data = @{ type = 'programacion'; attributes = @{ claveSala = 'SALA-01'; inicioProgramado = $hora.ToString('yyyy-MM-ddTHH:mm:00') } } }
  Paso 'Quirofano: solicitar y programar cirugia' ($g.codigo -in 200, 201) "$($s.codigo)/$($g.codigo) $fs $(if ($g.codigo -notin 200,201) { $s.texto + $g.texto })"
} else { Paso 'Quirofano: la cirugia ya estaba programada' $true '' }

# 6. TS pregunta a todos por el mismo paciente.
Write-Host "`nTS consulta a los modulos reales:"
$ts = 'http://localhost:5080/api/integracion'
$x = Pedir GET "$ts/paciente/$uuid/expediente"; Paso 'TS -> Expediente' ($x.codigo -eq 200) "$($x.codigo) $($x.json.data.attributes.numeroExpediente)"
foreach ($q in @(@('TS -> Piso', "$ts/paciente/$uuid/ubicacion"), @('TS -> Consulta Externa', "$ts/paciente/$uuid/citas"), @('TS -> Quirofano', "$ts/cirugias?fecha=$hoy&pacienteUuid=$uuid"))) {
  $x = Pedir GET $q[1]; $n = @($x.json.data).Count; Paso $q[0] ($x.codigo -eq 200 -and $n -ge 1) "$($x.codigo), $n registro(s)"
}
# Almacen: TS pide una silla de ruedas para el egreso y la vuelve a consultar por folio (idempotente por folioReferencia).
$s = Pedir POST 'http://localhost:5080/api/equipo-egreso/form' $null @{ folioReferencia = "TS-INTEG-$(Get-Date -Format yyyyMMdd)"; pacienteUuid = $uuid; fechaRequerida = "$((Get-Date).AddDays(5).ToString('yyyy-MM-dd'))T10:00:00-06:00"
  claveEquipo = 'ALM-EQ-SILLA-TS'; cantidad = 1; receptorNombre = 'Familiar Prueba'; receptorRelacion = 'HERMANO'; indicacionReferencia = 'PRUEBA INTEGRACION'
  indicacionPersonalUuid = $medico }
$fe = $s.json.data.attributes.folioSolicitud
$x = Pedir GET "http://localhost:5080/api/equipo-egreso/$fe"; Paso 'TS -> Almacen (equipo de egreso)' ($fe -and $x.codigo -eq 200) "$($s.codigo)/$($x.codigo) $($x.json.data.attributes.estado)$(if (-not $fe) { $s.texto })"
Write-Host ''
if ($script:fallas -eq 0) { Write-Host "Recorrido completo. Paciente: $uuid" -ForegroundColor Green } else { Write-Host "$($script:fallas) paso(s) con problema. Paciente: $uuid" -ForegroundColor Red }
exit $script:fallas
