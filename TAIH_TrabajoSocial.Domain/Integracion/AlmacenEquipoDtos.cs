namespace TAIH_TrabajoSocial.Domain;

// Integración con Almacén para equipo de egreso (CU-18/CU-19).
// Contrato de Almacén: SIN envoltura JSON:API (body y respuesta planos).

// TS -> Almacén: crear solicitud de equipo.
public class SolicitudEquipoRequest
{
    public string? FolioReferencia { get; set; }          // prefijo "TS-", máx 100, único por plan
    public Guid? Caso { get; set; }                       // CU-18: caso al que pertenece el plan de egreso (para guardar el folio)
    public Guid PacienteUuid { get; set; }                // el de Expediente
    public string? FechaRequerida { get; set; }           // ISO 8601 CON zona, ej. 2026-12-20T10:00:00-06:00
    public IndicacionClinicaDto? IndicacionClinica { get; set; }
    public ReceptorDto? ReceptorPrevisto { get; set; }
    public List<PartidaEquipoDto> Partidas { get; set; } = new();   // 1-20 claves, cantidad 1-100
}

public class IndicacionClinicaDto
{
    public Guid? PersonalUuid { get; set; }               // clínico que indica
    public string? Referencia { get; set; }               // máx 200; NO mandar diagnósticos ni expediente
}

public class ReceptorDto
{
    public string? Nombre { get; set; }                   // máx 200
    public string? Relacion { get; set; }                 // máx 50 (ej. HIJA)
}

public class PartidaEquipoDto
{
    public string? ClaveEquipo { get; set; }              // ej. ALM-EQ-SILLA-TS
    public int Cantidad { get; set; }
}

// #4: versión PLANA para el formulario del front (una sola partida).
// El controller la convierte a SolicitudEquipoRequest (con partidas[]).
public class EquipoEgresoFormDto
{
    public string? FolioReferencia { get; set; }          // TS-...
    public Guid? Caso { get; set; }                       // para guardar el folio en el plan (CU-18)
    public Guid PacienteUuid { get; set; }
    public string? FechaRequerida { get; set; }           // ISO 8601 con zona
    public string? ClaveEquipo { get; set; }              // la partida
    public int Cantidad { get; set; }
    public string? ReceptorNombre { get; set; }
    public string? ReceptorRelacion { get; set; }
    public string? IndicacionReferencia { get; set; }
    public Guid? IndicacionPersonalUuid { get; set; }
}

// Respuesta de Almacén (creación y consulta usan el MISMO contrato, plano).
// Campos no usados por nosotros (equipos, reservas) se ignoran al deserializar.
public class SeguimientoEquipoDto
{
    public Guid SolicitudId { get; set; }
    public string? FolioSolicitud { get; set; }           // lo que guardamos en el plan de egreso
    public string? FolioReferencia { get; set; }
    public Guid PacienteUuid { get; set; }
    public string? Estado { get; set; }                   // SOLICITADO/AUTORIZADO/ENTREGADO_PARCIAL/ENTREGADO/DEVUELTO_PARCIAL/DEVUELTO/RECHAZADO/CANCELADO
    public string? Motivo { get; set; }                   // última decisión; NO es resolución clínica
    public string? FechaRequerida { get; set; }
    public List<PartidaSeguimientoDto> Partidas { get; set; } = new();
}

// Cantidades acumuladas por partida. pendiente = solicitada - entregada (no es "sin devolver").
public class PartidaSeguimientoDto
{
    public string? ClaveEquipo { get; set; }
    public int Solicitada { get; set; }
    public int Autorizada { get; set; }
    public int Entregada { get; set; }
    public int Pendiente { get; set; }
    public int Devuelta { get; set; }
}
