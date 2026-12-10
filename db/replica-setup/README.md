# Réplica real — Replicación transaccional (SQL Server)

Monta dos instancias de SQL Server y replica la primaria en la réplica, en continuo.
La app **escribe en la primaria** (Commands) y **lee de la réplica** (Queries) — así se
distribuye la demanda con CQRS.

```
  App .NET
  ├── Commands (escritura) ──► sqlprimary  (localhost:14330)  ──┐  replicación
  └── Queries  (lectura)   ──► sqlreplica  (localhost:1434)  ◄──┘  transaccional continua
```

## Archivos

```
docker-compose.yml          dos instancias (sqlprimary + sqlreplica), con SQL Agent
primary/
  init.sql                  crea la BD, tablas, SPs, usuario de app (SOLO en la primaria)
  01-servername.sql         fuerza @@SERVERNAME = sqlprimary
  02-distribution.sql       configura el distribuidor local + publicador
  03-publication.sql        publicación transaccional + 35 artículos + snapshot
  04-subscription.sql       suscripción push hacia la réplica
replica/
  01-servername.sql         fuerza @@SERVERNAME = sqlreplica
  02-create-db.sql          crea la BD vacía destino
```

## Pasos (en orden)

> Password de `sa` en ambos: `Admin_TAIH_2026!`. Cámbiala si quieres.
> `SQLCMD` dentro del contenedor: `/opt/mssql-tools18/bin/sqlcmd` (usa `-C` para confiar en el cert).

**1. Levantar los contenedores**
```bash
docker compose up -d
# espera ~30 s a que ambos arranquen
```

**2. Arreglar @@SERVERNAME en las dos instancias y reiniciar**
```bash
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/01-servername.sql
docker exec taih-sqlreplica /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/01-servername.sql
docker restart taih-sqlprimary taih-sqlreplica
# espera otra vez a que arranquen
```

**3. Crear carpeta de snapshot, la BD en primaria y la BD vacía en réplica**
```bash
docker exec taih-sqlprimary mkdir -p /var/opt/mssql/repldata
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/init.sql
docker exec taih-sqlreplica /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/02-create-db.sql
```

**4. Distribuidor + publicación (en la primaria)**
```bash
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/02-distribution.sql
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/03-publication.sql
# espera ~1 min a que el snapshot termine (ver estado abajo)
```

**5. Suscripción (en la primaria, cuando el snapshot ya acabó)**
```bash
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -i /scripts/04-subscription.sql
```

**6. Probar que replica**
```bash
# escribe en la primaria
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -Q "USE TAIH_TrabajoSocial; EXEC dbo.post_solicitud @id_paciente=1001,@modulo_origen='Urgencias',@prioridad='Alta';"
# en unos segundos aparece en la réplica
docker exec taih-sqlreplica /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -Q "USE TAIH_TrabajoSocial; SELECT COUNT(*) FROM dbo.ts_solicitud;"
```

## Cómo lo consume la app (.NET, parte B)

Dos cadenas de conexión en `appsettings.json`:
```json
"ConnectionStrings": {
  "Primary": "Server=localhost,14330;Database=TAIH_TrabajoSocial;User Id=taih_app;Password=App_TAIH_2026!;TrustServerCertificate=True",
  "Replica": "Server=localhost,1434;Database=TAIH_TrabajoSocial;User Id=taih_app;Password=App_TAIH_2026!;TrustServerCertificate=True"
}
```
Los **Command handlers** usan `Primary`; los **Query handlers** usan `Replica`.

## Comandos útiles

```bash
# estado del snapshot / replicación
docker exec taih-sqlprimary /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Admin_TAIH_2026!' -C -Q "USE distribution; SELECT * FROM MSsnapshot_history ORDER BY time DESC;"
```

## Notas honestas (puede requerir ajustes en tu máquina)

- **SQL Agent debe estar corriendo** (ya va en el compose con `MSSQL_AGENT_ENABLED=true`). Si los agentes no arrancan, la replicación no avanza.
- **`@@SERVERNAME`** es el punto que más falla en Linux/Docker: por eso el paso 2 + reinicio. Verifica con `SELECT @@SERVERNAME` que diga `sqlprimary` / `sqlreplica`.
- La **consistencia es eventual**: la réplica va con un pequeño retraso. Una lectura inmediata tras una escritura puede no reflejarla aún.
- No pude probar esto contra un SQL Server real desde donde lo generé; la secuencia es la estándar, pero si algún `sp_` se queja, casi siempre es por el servername o por el Agent. Si te traba, me pasas el error y lo afinamos.
- Si el profe acepta algo más simple para la demo, la alternativa es dos instancias **sin** replicación y que la app solo rutee lectura/escritura — pero eso no es "réplica real".
