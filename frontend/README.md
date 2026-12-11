# Frontend de Trabajo Social

Aplicación Angular para los flujos de atención, egreso y consultas de Trabajo Social. Usa las rutas del módulo bajo `/api/trabajo-social` y la consulta de casos por paciente para seleccionar el caso de trabajo.

## Desarrollo local

Con Node.js 22.12 o 24 LTS y la API ejecutándose en `http://127.0.0.1:5180`, abre una terminal en `frontend` y ejecuta:

```powershell
npm.cmd ci
npm.cmd start
```

Abre [Trabajo Social](http://127.0.0.1:4200). Angular reenvía las solicitudes de `/api` a la API mediante `proxy.conf.json`. Si la API usa otro puerto, ajusta el destino en ese archivo y reinicia Angular.

- **Buscar caso** localiza casos por ID de paciente y permite reutilizar su UUID en las operaciones.
- **Configurar acceso** acepta el token que emita Seguridad si el despliegue usa Bearer. Se guarda en memoria de la pestaña. Si el host usa una sesión por cookie, las peticiones del mismo origen pueden usar esa sesión.
- Para verificar una escritura, registra una orientación y vuelve a guardar el mismo formulario. El frontend reutiliza la clave de idempotencia para el mismo envío. **Preparar otro registro** inicia una operación nueva después de una respuesta exitosa.

Los endpoints protegidos requieren que Seguridad conecte la autenticación al host. Las consultas y escrituras requieren que los procedimientos estén instalados en las bases que usa la API. La creación de dictámenes prequirúrgicos y formatos de egreso neonatal requiere el adaptador clínico del hospital. Consulta la [guía de SQL y configuración](../db/trabajo-social/README.md).

## Compilar y publicar

```powershell
npm.cmd run build
```

Publica `dist/trabajo-social/browser` en el mismo origen que la API, o configura un proxy inverso que reenvíe `/api` al backend. Conserva el tipo de contenido de los PDF y los encabezados de autenticación durante el reenvío.

## Pruebas en el navegador

Con Google Chrome instalado, ejecuta `npm.cmd test` desde `frontend`. Playwright arranca Angular si el servidor de desarrollo está apagado. Las pruebas simulan las respuestas de los flujos protegidos.

Para incluir la comprobación del proxy contra la API real, inicia la API en el puerto `5180` con acceso a SQL Server y ejecuta:

```powershell
$env:TAIH_TEST_REAL_API = '1'
npm.cmd test
```
