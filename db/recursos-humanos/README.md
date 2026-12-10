# Recursos Humanos e Integración (Persona 3)

Scripts idempotentes (`CREATE OR ALTER`) que se corren **después de `db/init.sql`**.

| Script | Dónde se corre | Qué contiene |
|---|---|---|
| `01-rh-lecturas.sql` | Primaria **y** réplica | SP `get_` (los Query handlers leen de la réplica; la replicación solo copia tablas) |
| `02-rh-escrituras.sql` | Solo primaria | SP `post_` / `patch_` (los cambios llegan a la réplica por la replicación) |

```bash
sqlcmd -S localhost,1433 -U sa -P <pass> -C -I -i db/recursos-humanos/01-rh-lecturas.sql
sqlcmd -S localhost,1433 -U sa -P <pass> -C -I -i db/recursos-humanos/02-rh-escrituras.sql
sqlcmd -S localhost,1434 -U sa -P <pass> -C -I -i db/recursos-humanos/01-rh-lecturas.sql
```

`-I` activa `QUOTED_IDENTIFIER` (lo necesita el índice filtrado de `init.sql`).

## SP de `init.sql` que se reemplazan

| SP | Cambio |
|---|---|
| `get_empleado` | Filtra por estado y regresa uuid de puesto y área |
| `get_personal_x_modulo` | `WITH (NOLOCK)` |
| `get_estatus_social` | Agrega `es_medico_legal` para que la API oculte el detalle (CU-41) |
| `post_empleado` | Recibe uuid de puesto y área y ocupa una plaza libre (RH-07: sin plaza no hay alta) |
| `patch_empleado` | Ya no cambia puesto/área: eso es un movimiento (RH-09) para conservar historial |
| `post_baja_empleado` | Libera la plaza, avisa de turnos pendientes (`@forzar`) y deja el movimiento en el historial (RH-08) |
| `post_incidencia` | Valida fechas y traslapes; Permiso/Vacaciones quedan `PorAutorizar` (RH-06) |

## Endpoints

| Caso de uso | Endpoint |
|---|---|
| RH-01 | `GET /api/empleados?area=&estado=` · `PATCH /api/empleados` |
| RH-02 | `GET/POST/PATCH /api/organizacion/puestos` · `GET/POST /api/organizacion/plazas` |
| RH-03 | `GET/POST/PATCH /api/organizacion/areas` |
| RH-04 | `GET/POST /api/jornada/asistencia` |
| RH-05 | `GET /api/jornada/turnos` · `GET/POST /api/jornada/rol-turnos` |
| RH-06 | `GET/POST/PATCH /api/jornada/incidencias` |
| RH-07 | `POST /api/empleados` |
| RH-08 | `POST /api/empleados/baja` |
| RH-09 | `POST /api/empleados/movimientos` · `GET /api/empleados/{uuid}/movimientos` |
| RH-10 | `GET /api/empleados/modulo/{area}` (`get_personal_x_modulo`) |
| RH-11 | `GET /api/empleados/{uuid}` |
| RH-12 | `GET /api/empleados/{uuid}/validacion?area=` |
| Roles por módulo | `GET/POST /api/organizacion/roles` · `GET/POST /api/organizacion/roles-modulo` |
| CU-37 a CU-40 | `POST /api/eventos` · `GET /api/eventos?tipo=&procesado=` · `PATCH /api/eventos/{uuid}/atendido` |
| CU-41 | `GET /api/estatus-social/{idPaciente}` (`get_estatus_social`) |
| CU-45 | `GET /api/empleados/trabajadores-sociales?fecha=` |
| CU-46 | `GET/POST/PATCH /api/catalogos/prioridades` · `GET/POST/PATCH /api/catalogos/niveles` |
