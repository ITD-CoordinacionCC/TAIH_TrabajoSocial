# TAIH_TrabajoSocial — Parte de Cesarin (base + entrada y valoración)

Clean Architecture + **CQRS con MediatR** + **réplica** (lecturas → réplica, escrituras → primaria).

**Conectar con los demás módulos (todos los módulos reales con Docker):** ver [integracion/README.md](integracion/README.md).

Los flujos bajo `/api/trabajo-social` tienen una [guía de configuración, migraciones y rutas](db/trabajo-social/README.md).

## Proyectos
- **TAIH_TrabajoSocial.Api** — controllers delgados; inyectan `IMediator` y hacen `Send`.
- **TAIH_TrabajoSocial.Application** — CQRS: `Commands` / `Queries` + `Handlers`, e interfaces
  (`IRepositoryRead`, `IRepositoryWrite`, contextos).
- **TAIH_TrabajoSocial.Domain** — entidades, **enums** (variables tipadas) y respuestas.
- **TAIH_TrabajoSocial.Infraestructura** — Dapper + stored procedures; `RepositoryRead` (réplica)
  y `RepositoryWrite` (primaria).

## Flujo de una operación
`Controller` → `_mediator.Send(Command/Query)` → `Handler` → `IRepositoryRead/Write` →
`DatabaseConfig` → **stored procedure** (`get_` en réplica, `post_/patch_` en primaria).

## Casos incluidos (parte P1)
- Pacientes: `GET /api/pacientes/{id}`
- Derechohabiencia: `GET /api/pacientes/{id}/derechohabiencia`, `POST /api/pacientes/derechohabiencia`
- Solicitudes: `GET /api/solicitudes`, `POST`, `PATCH`
- Casos: `GET /api/casos/paciente/{id}`, `POST`, `PATCH`
- Valoraciones: `POST /api/valoraciones`
- Estudios: `POST /api/estudios`

## Correr
1. Levanta la BD + réplica (ver `db/replica-setup`).
2. `dotnet restore` && `dotnet run --project TAIH_TrabajoSocial.Api`
3. Swagger en `https://localhost:xxxx/swagger`.

## Molde para agregar un caso nuevo (para los compañeros)
1. Entidad/enum en **Domain** (si hace falta).
2. Método en la interfaz de contexto (**Application/Interfaces/Context**) y su implementación
   en **Infraestructura/BD/Context** (llama al SP).
3. Exponerlo en `IRepositoryRead` (lectura) o `IRepositoryWrite` (escritura) + su `Repository`.
4. `Command`/`Query` + `Handler` en **Application**.
5. Endpoint en un **Controller** (`_mediator.Send(...)`).
