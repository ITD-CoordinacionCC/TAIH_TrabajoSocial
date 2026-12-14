# Prueba las rutas que los DEMÁS módulos le piden a Trabajo Social, con el mismo cuerpo que
# manda el código real de cada equipo. Necesita la BD cargada (.\integracion\inicializar-bd.ps1).
# OJO: registra avisos, solicitudes y canalizaciones de prueba (motivo "PRUEBA INTEGRACION").
#   .\integracion\probar-rutas-ts.ps1 [-Api http://localhost:5080]
param([string]$Api = 'http://localhost:5080')

$vigente = '11111111-1111-4111-8111-111111111111'
$noExiste = '99999999-9999-4999-8999-999999999999'
$marca = Get-Date -Format 'yyyyMMddHHmmss'
$script:fallas = 0

function Probar([string]$quien, [string]$metodo, [string]$ruta, [int]$esperado, $cuerpo = $null) {
  $p = @{ Uri = "$Api$ruta"; Method = $metodo; UseBasicParsing = $true; TimeoutSec = 20 }
  if ($null -ne $cuerpo) {
    $p.ContentType = 'application/json; charset=utf-8'
    $p.Body = [Text.Encoding]::UTF8.GetBytes(($cuerpo | ConvertTo-Json -Depth 8))
  }
  $texto = ''
  try { $r = Invoke-WebRequest @p; $codigo = [int]$r.StatusCode; $texto = $r.Content }
  catch {
    $codigo = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
    $texto = "$($_.ErrorDetails.Message)"
  }
  $bien = $codigo -eq $esperado
  if (-not $bien) { $script:fallas++ }
  $etiqueta = if ($bien) { '[OK]   ' } else { '[FALLA]' }
  Write-Host ("{0} {1,-17} {2,-5} {3} -> {4}" -f $etiqueta, $quien, $metodo, $ruta, $codigo) -ForegroundColor $(if ($bien) { 'Green' } else { 'Red' })
  if (-not $bien) { Write-Host "        esperado $esperado. $texto" }
  if ($bien -and $texto) { try { return ($texto | ConvertFrom-Json) } catch { } }
}

# --- Consultas ---
[void](Probar 'Urgencias/Farmacia' GET "/api/trabajo-social/pacientes/$vigente/derechohabiencia" 200)
[void](Probar 'Urgencias' GET "/api/trabajo-social/pacientes/$noExiste/derechohabiencia" 404)
[void](Probar 'Consulta Externa' GET "/api/externa/v1/pacientes/$vigente" 200)
$ce = Probar 'Consulta Externa' GET '/api/externa/v1/pacientes?curp=VIGE900101HDGRRS01' 200
if ($null -eq $ce.data.attributes.primerApellido) { Write-Host '[FALLA] primerApellido viene null y Consulta Externa lo rechaza' -ForegroundColor Red; $script:fallas++ }
[void](Probar 'Quirofano' GET "/api/pacientes/$vigente/identidad-consentimiento?folioReferencia=QX-1" 200)
$enf = Probar 'Piso' GET '/api/personal?rol=ENFERMERIA' 200
$personal = @($enf.data)[0].attributes.personalUuid
[void](Probar 'Exp/Farm/Quirof.' GET "/api/personal/$personal" 200)

# --- Piso: solicitud de intervención (CU 41/45/49) ---
$piso = @{ data = @{ type = 'solicitudIntervencion'; attributes = @{
  moduloOrigen = 'PH'; folioReferencia = "PH-TS-$marca"; pacienteUuid = $vigente; solicitanteUuid = $personal
  tipoIntervencion = 'SIN_RESPONSABLE'; motivo = 'PRUEBA INTEGRACION'; prioridad = 'NORMAL'; habitacion = '204'; cama = '204-B' } } }
$s = Probar 'Piso' POST '/api/solicitudes-intervencion' 201 $piso
$s2 = Probar 'Piso (reintento)' POST '/api/solicitudes-intervencion' 200 $piso
$folio = $s.data.attributes.folioSolicitud
if ($folio -and $folio -ne $s2.data.attributes.folioSolicitud) { Write-Host '[FALLA] el reintento devolvio otro folio' -ForegroundColor Red; $script:fallas++ }
if ($folio) {
  [void](Probar 'Piso' GET "/api/solicitudes-intervencion/$folio" 200)
  [void](Probar 'TS atiende' PATCH "/api/solicitudes-intervencion/$folio/estado" 200 @{ estado = 'ATENDIDA'; observaciones = 'PRUEBA INTEGRACION' })
  $e = Probar 'Piso ve el estado' GET "/api/solicitudes-intervencion/$folio" 200
  if ($e.data.attributes.estado -ne 'ATENDIDA') { Write-Host "[FALLA] estado=$($e.data.attributes.estado), se esperaba ATENDIDA" -ForegroundColor Red; $script:fallas++ }
}

# --- Urgencias: aviso ---
$aviso = @{ data = @{ type = 'aviso'; attributes = @{
  moduloOrigen = 'URG'; claveOrigen = [guid]::NewGuid().ToString(); folioReferencia = "URG-$marca"; tipoAviso = 'SIN_RESPONSABLE'
  pacienteUuid = $vigente; motivo = 'PRUEBA INTEGRACION'; descripcion = 'Enviado por Urgencias: PRUEBA INTEGRACION'
  fechaAviso = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'); fechaDefuncion = $null; requiereMinisterioPublico = $false } } }
[void](Probar 'Urgencias' POST '/api/externa/v1/avisos' 201 $aviso)
[void](Probar 'Urgencias (reint.)' POST '/api/externa/v1/avisos' 200 $aviso)

# --- Consulta Externa: canalización (cuerpo plano, sin sobre) ---
[void](Probar 'Consulta Externa' POST '/api/externa/v1/canalizaciones' 201 @{
  clave = [guid]::NewGuid().ToString(); clavePaciente = $vigente; servicioOrigen = 'CONSULTA_EXTERNA'; motivo = 'PRUEBA INTEGRACION'
  diagnostico = @{ codigoCie10 = 'Z60.2'; descripcion = 'Problemas relacionados con vivir solo' }; prioridad = 'ORDINARIA'
  medico = @{ nombre = 'Medico de Prueba'; cedulaProfesional = '1234567' }; fechaReferencia = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss') })

Write-Host ''
if ($script:fallas -eq 0) { Write-Host 'Todas las rutas que usan los demas modulos respondieron bien.' -ForegroundColor Green }
else { Write-Host "$($script:fallas) problema(s)." -ForegroundColor Red }
exit $script:fallas
