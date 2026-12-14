# Clona junto a este repo, en ..\TAIH_Modulos, los repos de los demás equipos en la rama que tiene su código.
# Si ya los tienes, los actualiza. No toca los que tengan cambios tuyos sin guardar.
#   .\integracion\clonar-modulos.ps1
param([string]$Modulos = (Join-Path $PSScriptRoot '..\..\TAIH_Modulos'))
$org = 'https://github.com/ITD-CoordinacionCC'
$null = New-Item -ItemType Directory -Force $Modulos
$Modulos = (Resolve-Path $Modulos).Path
$repos = [ordered]@{
  TAIH_Seguridad = 'features/develop'; TAIH_ConsultaExterna = 'main'; TAIH_Quirofano = 'develop'; TAIH_Almacen = 'develop'
  TAIH_ExpedienteClinico = 'features/expediente-clinico'; TAIH_PisoHospitalario = 'develop'; TAIH_Farmacias = 'develop'
  TAIH_Urgencias = 'develop'; TAIH_Imagenologia = 'develop'; TAHI_BancoSangre = 'integracion/frontend-api'
}
$fallas = 0
foreach ($r in $repos.Keys) {
  $d = Join-Path $Modulos $r; $rama = $repos[$r]
  if (-not (Test-Path "$d\.git")) {
    & git clone -q -b $rama "$org/$r.git" $d; $que = 'clonado'
  } elseif (& git -C $d status --porcelain --untracked-files=no) {
    Write-Host "[OMITIDO] ${r}: tiene cambios locales" -ForegroundColor Yellow; continue
  } elseif ((& git -C $d branch --show-current) -ne $rama) {
    Write-Host "[OMITIDO] ${r}: esta en otra rama (aqui se usa $rama)" -ForegroundColor Yellow; continue
  } else {
    & git -C $d fetch -q origin "${rama}:refs/remotes/origin/$rama"
    if ($LASTEXITCODE -eq 0) { & git -C $d merge -q --ff-only "origin/$rama" }
    $que = 'al dia'
  }
  if ($LASTEXITCODE -eq 0) { Write-Host "[OK] $r ($rama): $que" -ForegroundColor Green } else { Write-Host "[FALLA] $r" -ForegroundColor Red; $fallas++ }
}
exit $fallas
