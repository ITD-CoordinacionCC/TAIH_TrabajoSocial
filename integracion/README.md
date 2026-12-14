# Integración de Trabajo Social con los demás módulos

Cada módulo del hospital vive en **su propio repositorio** de `ITD-CoordinacionCC`. Aquí se levantan
todos con Docker y se conectan con TS dándole una **URL base por módulo**.

```
                    ┌──────── TS API :5080 ────────┐
 Frontend TS :4200 ─┤  Externa__ExpedienteUrl      ──► Expediente        :5104
                    │  Externa__PisoUrl            ──► Piso              :5106
                    │  Externa__ConsultaExternaUrl ──► Consulta Externa  :5180
                    │  Externa__QuirofanoUrl       ──► Quirófano         :5107
                    │  Externa__AlmacenUrl         ──► Almacén           :5110
                    │  Auth__TokenUrl              ──► Seguridad         :5089
                    └──────────────────────────────┘
```

## 1. Requisitos (una sola vez)

1. **Activar la virtualización** en la BIOS/UEFI (Intel VT-x / AMD-V o SVM). En el Administrador de
   tareas → Rendimiento → CPU debe decir *Virtualización: Habilitado*.
2. PowerShell **como administrador**: `wsl --install` y reinicia.
3. Instala **Docker Desktop** (https://www.docker.com/products/docker-desktop/) con el backend WSL 2,
   ábrelo y espera a que diga *Engine running*.
4. Comprueba: `docker version`.
5. Si al correr un script sale *"la ejecución de scripts está deshabilitada en este sistema"*, permite los
   locales una sola vez (no necesita administrador): `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
6. Instala **Git** y el **SDK de .NET 10** (Consulta Externa y Quirófano se publican antes de construir su
   imagen). Comprueba con `git --version` y `dotnet --version`.

## 2. Levantar todos los módulos

Abre Docker Desktop y, desde la raíz de este repo:

```powershell
.\integracion\clonar-modulos.ps1      # 0. clona (o actualiza) los repos de los demás en ..\TAIH_Modulos
.\integracion\levantar.ps1            # 1. TS: 2 SQL Server + API + pantalla
.\integracion\inicializar-bd.ps1      # 2. solo la primera vez: crea la BD y la réplica (10 a 15 min)
.\integracion\levantar-modulos.ps1    # 3. Seguridad, Consulta Externa, Quirófano, Almacén, Expediente y Piso
.\integracion\levantar-modulos.ps1 -Modulo farmacia,urgencias,imagenologia,banco-sangre   # 4. los demás
```

`levantar-modulos.ps1` no cambia el código de nadie: crea el `.env` que le falte a cada repo con claves
aleatorias, registra las cuentas en Seguridad, actualiza las bases creadas con una versión anterior y le
pasa a TS las direcciones reales (`integracion\.env`). Con `-Bajar` los detiene sin borrar datos.

Los módulos cambian seguido: **antes de probar, corre `clonar-modulos.ps1` y `levantar-modulos.ps1`**.

Probar, en este orden (se puede repetir):

```powershell
.\integracion\recorrido-paciente.ps1      # un paciente pasa por todos los módulos y TS lo consulta en cada uno
.\integracion\probar-modulos-hacia-ts.ps1 # CE, Piso, Farmacia, Urgencias y Quirófano le preguntan a TS
.\integracion\probar-rutas-ts.ps1         # las rutas de TS que usan los demás
```

Al final `recorrido-paciente.ps1` imprime el UUID del paciente: pégalo en http://localhost:4200 →
*Integración → Consultar otros módulos* para verlo en pantalla.

| Módulo | Pantalla | API | Cómo entrar en local |
|---|---|---|---|
| Trabajo Social | http://localhost:4200 | 5080 | directo |
| Seguridad | http://localhost:5089 | 5089 | `admin.seg`, contraseña en `TAIH_Seguridad\.env` |
| Expediente | http://localhost:5105 | 5104 | cuenta de Seguridad |
| Consulta Externa | http://localhost:5181 | 5180 | `recepcion.demo` / `medico.demo`, en `TAIH_ConsultaExterna\.env` |
| Piso | http://localhost:5206 | 5106 | nombre y rol, sin contraseña |
| Quirófano | http://localhost:5207 | 5107 | `qx.prueba` de Seguridad, contraseña `QX_PRUEBA_PASSWORD` en `TAIH_Modulos\secretos-integracion.env` |
| Almacén | http://localhost:5210 | 5110 | cuenta de Seguridad |
| Urgencias | http://localhost:5111 | 5111 | botones de acceso de prueba |
| Farmacia | http://localhost:5209 | 5109 | guarda los datos en memoria: se reinicia vacía |
| Imagenología | http://localhost:5027 | 5027 | acceso de prueba; no intercambia datos con TS |
| Banco de Sangre | http://localhost:5208 | — | su demo, en memoria; la pantalla solo dice "API operativa"; no intercambia datos con TS |

**La regla del paciente:** el `pacienteUuid` lo genera **Expediente** y todos usan ese. El paciente de los
datos de ejemplo de TS (`11111111-…`) no existe en los demás módulos.

### El token de Quirófano

Quirófano **ya no tiene endpoint de tokens**: el 12/dic/2026 quitó `POST /api/auth/token`, `alta-cuenta.sh`
y `QX_PROGRAMA_SIN_TOKEN`. Ahora solo acepta tokens de **Seguridad**:

| Para qué | Dónde se pide | Con qué |
|---|---|---|
| Un módulo (TS, Consulta Externa…) | `POST http://localhost:5089/connect/token`, formulario con `grant_type=client_credentials`, `client_id` y `client_secret` | la cuenta del módulo: TS usa `ts-backend` |
| Una persona (jefe, cirujano…) | `POST http://localhost:5089/api/auth/login`, JSON con `nombreUsuario` y `password` | un usuario con roles `QX_*` |

`levantar-modulos.ps1` registra las dos cosas. Para ver si Quirófano acepta el token de TS:

```powershell
$s = (Get-Content ..\TAIH_Modulos\secretos-integracion.env | Where-Object { $_ -like 'TS_BACKEND_SECRET=*' }).Substring(18)
$t = (Invoke-RestMethod http://localhost:5089/connect/token -Method Post -Body @{ grant_type='client_credentials'; client_id='ts-backend'; client_secret=$s }).access_token
Invoke-RestMethod "http://localhost:5107/api/externa/v1/cirugias?fecha=$(Get-Date -Format yyyy-MM-dd)" -Headers @{ Authorization = "Bearer $t" }
```

| Si sale | Es porque |
|---|---|
| 401 o 404 en `http://localhost:5107/api/auth/token` | esa ruta ya no existe; el token se pide a Seguridad |
| `Falta QX_SEGURIDAD_URL en .env` | el `.env` de Quirófano es de antes: corre `levantar-modulos.ps1 -Modulo seguridad,quirofano` |
| 401 de Quirófano en otra ruta | el token no es de la misma Seguridad que tiene en `QX_SEGURIDAD_URL` |
| 403 de Quirófano | el token es bueno pero la cuenta no tiene el módulo o el rol que pide esa ruta |
| `PERSONAL_NO_ENCONTRADO` | esa persona no está en el personal de tu TS; su UUID cambia en cada instalación (`GET /api/personal`) |
| TS no muestra cirugías | `docker logs taih-ts-api` dice qué respondió Quirófano |

## 3. Usar un módulo que está en otra máquina

En `integracion\.env` pon su dirección, por ejemplo `TS_URL_PISO=http://192.168.x.x:5106`, y corre
`.\integracion\levantar.ps1`.

Los secretos viven en `integracion\.env` y `TAIH_Modulos\secretos-integracion.env`. **No se suben a git.**

## 4. Mapa de contratos (verificado contra el código de cada repo, 14/dic/2026)

### Lo que TS consume

| Módulo | Endpoint del módulo | Endpoint de TS que lo usa | Estado |
|---|---|---|---|
| Expediente | `GET /api/pacientes/{uuid}` (sobre JSON:API) | `GET /api/integracion/paciente/{uuid}/expediente` | ✅ conectado en esta rama (antes el cliente existía pero nadie lo usaba) |
| Expediente | `POST /api/documentos-adjuntos` (type `documentoAdjunto`) | — | ⚠️ `EnviarNotaSocial` existe pero ningún flujo lo llama |
| Quirófano | `GET /api/externa/v1/cirugias?fecha=` | `GET /api/integracion/cirugias?fecha=&pacienteUuid=` | ✅ conectado en esta rama (antes estaba sin usar) |
| Piso | `GET /api/hospitalizaciones?pacienteUuid=` | `GET /api/integracion/paciente/{uuid}/ubicacion` | ✅ coincide |
| Consulta Externa | `GET /api/externa/v1/pacientes/{uuid}/citas` | `GET /api/integracion/paciente/{uuid}/citas` | 🔧 **corregido**: CE responde `data: [ {type, attributes} ]` y TS esperaba `data: {attributes: [...]}`; contra el CE real siempre salía vacío |
| Almacén | `POST/GET /api/solicitudes-equipo` (JSON plano) | `POST /api/equipo-egreso`, `GET /api/equipo-egreso/{folio}` | ✅ coincide |
| Seguridad | `POST /connect/token` (client_credentials) | token de servicio para todo lo anterior | ✅; 🔧 `appsettings.json` traía `TokenManual: "PEGA_AQUI..."` y TS mandaba ese texto como Bearer (401 seguro) |

### Lo que los demás consumen de TS (todas las rutas existen en la API de TS)

| Quién | Ruta de TS |
|---|---|
| Urgencias | `GET /api/trabajo-social/pacientes/{uuid}/derechohabiencia`, `POST /api/externa/v1/avisos` |
| Consulta Externa | `GET /api/externa/v1/pacientes/{uuid}`, `POST /api/externa/v1/canalizaciones` |
| Farmacia | `GET /api/trabajo-social/pacientes/{id}/derechohabiencia`, `GET /api/personal/{uuid}` |
| Quirófano | `GET /api/personal/{uuid}`, `GET /api/pacientes/{uuid}/identidad-consentimiento` |
| Piso | `POST /api/solicitudes-intervencion`, `GET /api/solicitudes-intervencion/{folio}`, `GET /api/personal?rol=ENFERMERIA` |
| Expediente | `GET /api/personal/{uuid}` |

Para que ellos te alcancen: tu API en `http://<TU-IP>:5080` y el puerto 5080 abierto en el firewall
(ver DEPLOY-RED.md).

## 5. Repos y puertos propuestos (para que nada choque)

| Módulo | Repo / rama con código | Puerto API | Nota |
|---|---|---|---|
| Trabajo Social | `TAIH_TrabajoSocial` / `develop` | **5080** | |
| Consulta Externa | `TAIH_ConsultaExterna` / `main` | **5180** | su compose usa 5080 por defecto → `API_PUERTO=5180` (en `develop` no hay código) |
| Almacén | `TAIH_Almacen` / `develop` | **5110** | su compose local usa 5080 → `ALMACEN_API_PUERTO=5110` |
| Expediente | `TAIH_ExpedienteClinico` / **`features/expediente-clinico`** | 5104 | `main`/`develop` solo tienen la plantilla vacía |
| Banco de Sangre | `TAHI_BancoSangre` / **`integracion/frontend-api`** | **5108** | `develop`/`main` vacíos; usa 5089 = Seguridad |
| Seguridad | `TAIH_Seguridad` / `features/develop` | 5089 | su compose publica `127.0.0.1:8080` (solo local) |
| Piso | `TAIH_PisoHospitalario` / `develop` | 5106 | |
| Quirófano | `TAIH_Quirofano` / `develop` | 5107 | |
| Farmacia | `TAIH_Farmacias` / `develop` | 5109 | |
| Urgencias | `TAIH_Urgencias` / `develop` | 5111 | |
| Imagenología | `TAIH_Imagenologia` / `develop` | 5027 | |

## 6. Pendientes conocidos

- `GET /api/integracion/paciente/{idPaciente:int}` y `.../programacion-quirurgica` siguen siendo
  **stubs** (`IntegracionExterna`, responden "(simulado)"). Las versiones reales son las de la sección 4.
- `IVerificacionesClinicas` e `IEntregaEventos` no están registrados: dictamen prequirúrgico y
  formato RN responden 503 y el worker de eventos no entrega nada a otros módulos (ver
  `db/trabajo-social/README.md`).
- Cinco equipos llaman a TS y está probado; **Expediente → TS** (validar derecho al abrir un expediente
  con usuario) quedó configurado pero no probado: necesita un usuario con rol de Registro en Seguridad.
- Algunos módulos siguen simulando **entre ellos** lo que no toca a TS (ej. Piso con Farmacia). Aquí se
  conectaron Urgencias → Expediente y Piso → Expediente.
- Si Docker Desktop no abre y menciona `engine.sock`: renombra `%LOCALAPPDATA%\docker-secrets-engine`.
- Los 38 contenedores usan unos 6 GB. Con 8 GB de RAM levanta los módulos por partes.
