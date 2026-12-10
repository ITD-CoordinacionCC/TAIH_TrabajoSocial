# Flujos adicionales de Trabajo Social

La API integra los CU-13, CU-15 a CU-31, CU-34, CU-42 y CU-47 bajo `/api/trabajo-social`.

## Configuración

1. En la primaria, aplica el esquema base del repositorio y ejecuta `01_esquema.sql`, `02_primaria.sql`, `04_salida_primaria.sql` y `05_alertas_primaria.sql` en la base de Trabajo Social.
2. Ejecuta `08_publicacion.sql` en la base publicada después de crear `TAIH_pub`. Genera y aplica el snapshot requerido para los artículos nuevos y verifica que se hayan replicado las columnas agregadas por `01_esquema.sql`.
3. En la réplica, una vez disponibles tablas y columnas, aplica `03_replica.sql`, `06_quirofano_replica.sql` y `07_piso_replica.sql`. Otorga `EXECUTE` sobre los procedimientos que utiliza cada identidad de conexión.
4. Configura `ConnectionStrings:Primary` y `ConnectionStrings:Replica`. Para usar las rutas protegidas, el equipo de Seguridad debe conectar su esquema de autenticación al host de la API y hacer disponible la identidad autenticada antes de la autorización.
5. Registra un adaptador `IVerificacionesClinicas` conectado a Quirófano y Expediente Clínico. La creación de dictámenes y formatos RN devuelve 503 hasta que se registre ese adaptador. Para habilitar el despacho y los recordatorios, registra `IEntregaEventos` con los destinos del hospital y llama a `AddEntregasTrabajoSocial()` antes de construir el host.

### Identidad y acceso

La identidad que proporciona Seguridad debe incluir el claim `empleado_uuid` con el UUID de RH y el rol `TrabajadorSocial` o `CoordinadorTrabajoSocial` reconocido por ASP.NET Core. SQL comprueba que el empleado esté activo. Para filas ligadas a un caso, el acceso se limita al responsable y al coordinador. Las quejas y notas sin caso usan el UUID del autor registrado por Trabajo Social. Los datos preexistentes sin autoría registrada quedan disponibles al coordinador. La firma es un registro con la identidad autenticada. La autorización de egreso RN requiere un coordinador distinto de quien firmó.

Los clientes de integración usan identidades de servicio con tokens emitidos por el hospital. Asigna el claim `permiso=trabajo-social:dictamen:leer` a Quirófano y `permiso=trabajo-social:egreso-rn:leer` a Piso. Piso obtiene el folio del evento de autorización.

### Flujos que conectan con otros módulos

| Flujo | Punto de conexión |
|---|---|
| Derivación | El adaptador entrega `Modulo.Derivacion` al módulo indicado. El resultado y motivo se guardan con el PATCH de derivación. Para destinos sin integración, usa el PDF. |
| Egreso | `Piso.EstadoEgreso` entrega los estados de CU-19 y CU-28. El flujo sin red guarda la alternativa interna, traslado y fecha efectiva, o los pendientes sociales. |
| Seguimiento | Guarda la revisión de citas de Consulta Externa y el próximo contacto. El worker emite el recordatorio. El cierre ordinario utiliza el flujo existente de cierre de caso social (CU-07). |
| Familia e identidad | `Expediente.Nota` lleva el contacto del responsable; `Modulo.FamiliarLocalizado` permite responder al solicitante. `Expediente.ValidarIdentidad` transmite la referencia de evidencia cuando se confirma una posible identidad. Expediente, dueño de ese dato según la decisión posterior del equipo, aplica la actualización y comunica el resultado a Urgencias. |
| Aviso y defunción | El aviso registra autoridad, oficio por referencia, receptor y respuesta. Se marca el caso médico-legal en la primaria. El oficio se gestiona con el almacenamiento documental del hospital. El aviso de defunción llega por el flujo existente y el registro de atención llama al procedimiento existente `patch_caso_social` en la misma transacción. |
| Notas e informes | `Expediente.Nota` lleva el documento al expediente. El worker cambia el estado a `Sincronizada` al recibir confirmación. Firmar un informe genera su nota automáticamente. La portada y el cuerpo de los PDF usan un formato básico de texto en español. |
| Validación prequirúrgica | Quirófano recibe `Quirofano.Dictamen` y puede consultar por paciente y cirugía. La validación decide con el recuento de resultados aptos comunicados por Banco de Sangre y con las verificaciones sociales registradas. Las urgencias se dictaminan `AptoConPendientes`; se aplica la decisión del equipo de excluir cuotas. |
| Egreso RN | El POST registra la solicitud de Piso ya recibida, verifica el binomio y genera el documento. El PDF para Piso se habilita al autorizar y se emite `Piso.FormatoAutorizado` junto con la nota para Expediente. Si falla la verificación se devuelve 409 para escalar por el flujo de aviso cuando proceda. |
| Alertas | El worker emite eventos por trámite vencido, donadores incompletos y seguimiento programado. Las fechas sin hora se comparan con la fecha UTC. |

El adaptador del hospital traduce cada `Tipo` y su JSON `Datos` al contrato del módulo correspondiente y aplica el enrutamiento al solicitante original en los flujos de CU-24/25. La solicitud de Piso y los avisos recibidos de alta, cirugía o defunción se conectan mediante los consumidores del equipo. Las duraciones de búsqueda de familiar, el número de intentos y la política de escalamiento se aplican en la operación clínica con los registros de Trabajo Social. La firma registrada es funcional y queda ligada al empleado; un proveedor de firma criptográfica o un formato institucional oficial son integraciones adicionales.

## Uso HTTP

Los Handlers crean `dynamic parametros = new ExpandoObject();` y asignan en ejecución las propiedades que necesita cada procedimiento, por ejemplo `parametros.caso = r.Caso;`. Infraestructura recibe el objeto a través de la interfaz de repositorio y lo pasa a `DynamicParameters` de Dapper. Los contratos HTTP, los Commands, las Queries y los resultados conservan sus tipos explícitos.

Todas las rutas parten de `/api/trabajo-social`. Cada POST o PATCH recibe el encabezado `Idempotency-Key` con un UUID generado por el cliente. Reutilízalo si reintentas la misma operación, incluso después de perder la respuesta. En POST el UUID de la clave es también el folio del recurso. Para otro cambio usa una clave distinta. Las respuestas de escritura contienen `codigo`, `mensaje` y `uuid`.

```http
POST /api/trabajo-social/orientaciones?caso=ae038599-f2eb-4c99-8c8a-c51decbee876
Content-Type: application/json
Idempotency-Key: 5b7246e5-d829-47fe-9e14-8a45ac70efbc

{
  "dirigidoA": "Familiar",
  "tema": "Reglamento de visitas",
  "contenido": "Se informó el horario de visitas",
  "materialEntregado": "Guía de ingreso"
}
```

Los listados aceptan `uuid`, `caso`, `paciente`, `desde` inclusivo, `hasta` exclusivo, `offset` y `limite` según el recurso. `cirugiaRef` aplica a donadores y validaciones. En estadísticas indica además `tipo` (`Apoyos`, `Solicitudes`, `MedicoLegales`, `NivelSocioeconomico` o `Carga`). Para el dictamen de Quirófano son obligatorios `paciente` y `cirugiaRef`.

| CU | Método | Ruta relativa |
|---|---|---|
| 13 | POST | `orientaciones?caso={uuid}` |
| 13 | GET | `orientaciones` |
| 15 | POST | `donadores?caso={uuid}` |
| 15 | PATCH | `donadores/{uuid}` |
| 15 | POST | `donadores/{gestion}/resultados` |
| 15 | GET | `donadores` |
| 15 | GET | `donadores/{gestion}/resultados` |
| 16 | POST | `tramites?caso={uuid}` |
| 16 | PATCH | `tramites/{uuid}` |
| 16 | GET | `tramites` |
| 17 | POST | `derivaciones?caso={uuid}` |
| 17 | PATCH | `derivaciones/{uuid}` |
| 17 | GET | `derivaciones` |
| 17 | GET | `derivaciones/{uuid}/pdf` |
| 18 | POST | `planes-egreso?caso={uuid}` |
| 18 | GET | `planes-egreso` |
| 19 | PATCH | `planes-egreso/{uuid}/apoyo` |
| 20 | POST | `seguimientos?caso={uuid}` |
| 20 | GET | `seguimientos` |
| 21 | POST | `quejas?caso={uuid} (opcional)` |
| 21 | GET | `quejas` |
| 22 | PATCH | `quejas/{uuid}/gestion` |
| 23 | POST | `crisis?caso={uuid}` |
| 23 | GET | `crisis` |
| 24 | POST | `contactos-familiares?caso={uuid}` |
| 24 | GET | `contactos-familiares` |
| 25 | POST | `identificaciones?caso={uuid}` |
| 25 | GET | `identificaciones` |
| 26 | POST | `avisos-autoridad?caso={uuid}` |
| 26 | PATCH | `avisos-autoridad/{uuid}` |
| 26 | GET | `avisos-autoridad` |
| 27 | POST | `defunciones?caso={uuid}` |
| 27 | GET | `defunciones` |
| 28 | PATCH | `planes-egreso/{uuid}/sin-red` |
| 29 | POST | `informes?caso={uuid}` |
| 29 | PATCH | `informes/{uuid}/firma` |
| 29 | GET | `informes` |
| 30 | GET | `estadisticas` |
| 31 | GET | `estudios` |
| 31 | GET | `informes/{uuid}/pdf` |
| 31 | GET | `estudios/{uuid}/pdf` |
| 34 | POST | `notas-sociales?caso={uuid} (opcional)` |
| 34 | GET | `notas-sociales` |
| 42 | POST | `validaciones-prequirurgicas` |
| 42 | GET | `validaciones-prequirurgicas` |
| 42 | GET | `quirofano/dictamen` |
| 47 | POST | `formatos-egreso-rn` |
| 47 | PATCH | `formatos-egreso-rn/{uuid}/firma` |
| 47 | PATCH | `formatos-egreso-rn/{uuid}/autorizacion` |
| 47 | GET | `formatos-egreso-rn` |
| 47 | GET | `formatos-egreso-rn/{uuid}/pdf` |
| 47 | GET | `piso/formatos-egreso-rn/{uuid}/pdf` |

## Verificación antes de integrar

Se revisó la sintaxis T-SQL y la correspondencia entre los procedimientos y los parámetros usados por los adaptadores. El paquete requiere probarse en el repositorio real con su versión de MediatR, su autenticación y ambas bases. Pruebas de aceptación sugeridas:

- Registrar una orientación y reintentar con la misma clave. Verificar un solo registro y el mismo folio.
- Registrar un resultado apto y comprobar el avance. Verificar dictámenes de cirugía urgente y de cirugía programada con donadores incompletos.
- Simular que Expediente no responde. Verificar que la nota queda pendiente y pasa a sincronizada tras un reintento confirmado.
- Consultar un caso médico-legal con responsable, coordinador y otro trabajador. Probar también los dos PDF de CU-31.
- Intentar autorizar el egreso RN antes de firmar y con el mismo empleado. Probar la descarga de Piso después de la autorización y la replicación.
