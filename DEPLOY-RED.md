# Desplegar Trabajo Social en la red (API + BD en Docker)

Todo corre en la red `taih-net` del compose. La API habla con las BD por nombre de servicio
(`sqlprimary` / `sqlreplica`), así que no dependes de `localhost`.

## 1. Levantar todo (API + primaria + réplica)

```powershell
cd db\replica-setup
docker compose up -d --build      # construye la imagen de la API y levanta los 3 contenedores
```

## 2. Preparar las BD (solo la primera vez / BD limpia)

Las BD arrancan vacías. Aplica los scripts como siempre (ver `db/replica-setup/README.md` y
`db/trabajo-social/README.md`): esquema + replicación en la primaria, y los SP de lectura + el
usuario `taih_app` en la réplica, más los scripts de integración `08`–`14`.
> Si ya tienes tu volumen con datos, se conserva (los volúmenes son persistentes); no hace falta rehacerlo.

Después de aplicar scripts, reinicia la API para que tome la BD lista:
```powershell
docker compose restart api
```

## 3. Probar

- Local: `http://localhost:5080/swagger`
- En red (lo que les pasas a los otros equipos): `http://<TU-IP>:5080`
  - Tu IP en Windows: `ipconfig` (IPv4 de tu adaptador de red).
  - Si no te alcanzan, abre el **puerto 5080** en el Firewall de Windows (regla de entrada).

## 4. Encender la auth de Seguridad (cuando publiquen su URL de red)

En el servicio `api` del `docker-compose.yml`, descomenta y llena:
```yaml
- Auth__Authority=http://<IP-SEGURIDAD>:5089
- Auth__TokenUrl=http://<IP-SEGURIDAD>:5089/connect/token
- Auth__ClientSecret=<secreto de secretos\cliente-ts-backend.txt>
```
El `Auth__ClientId=ts-backend` ya está puesto. **El secret va por variable de entorno, nunca en git.**
Luego `docker compose up -d` para recrear el contenedor con la nueva config.

## Comandos útiles

```powershell
docker compose logs -f api         # ver logs de la API
docker compose ps                  # estado de los contenedores
docker compose down                # bajar todo (los datos quedan en los volúmenes)
docker compose up -d --build api   # reconstruir solo la API tras cambios de código
```
