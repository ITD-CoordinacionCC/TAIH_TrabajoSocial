namespace TAIH_TrabajoSocial.Domain;

// Piso Hospitalario -> POST /api/solicitudes-intervencion (lo que nos mandan).
public class SolicitudIntervencionRequest
{
    public string? ModuloOrigen { get; set; }        // PH, URG, CE...
    public string? FolioReferencia { get; set; }     // folio del emisor (idempotencia)
    public Guid? PacienteUuid { get; set; }
    public Guid? SolicitanteUuid { get; set; }
    public string? TipoIntervencion { get; set; }    // SIN_RESPONSABLE, DEFUNCION, SEGUIMIENTO_ALTA...
    public string? Motivo { get; set; }
    public string? Prioridad { get; set; }           // NORMAL / URGENTE
    public string? Habitacion { get; set; }
    public string? Cama { get; set; }
}

// Respuesta al crear (o idempotente): folio nuestro + estado.
public class SolicitudIntervencionCreadaDto
{
    public string? FolioSolicitud { get; set; }
    public string? Estado { get; set; }
}

// Respuesta al consultar estado (GET /{folio}).
public class SolicitudIntervencionEstadoDto
{
    public string? FolioSolicitud { get; set; }
    public string? Estado { get; set; }
    public Guid? TrabajadorSocialUuid { get; set; }
    public string? Observaciones { get; set; }
    public DateTime? FechaAtencion { get; set; }
}

// Lo que devuelve el SP post_solicitud_intervencion (incluye codigo/mensaje HTTP y si fue creada).
public class SolicitudIntervencionResultadoEntity
{
    public string? Codigo { get; set; }       // "201" creada, "200" ya existía, "400" inválida
    public string? Mensaje { get; set; }
    public string? FolioSolicitud { get; set; }
    public string? Estado { get; set; }
    public bool Creada { get; set; }
}

// Fila completa (get_solicitud_intervencion_x_folio). Mapea snake_case -> PascalCase (Dapper).
public class SolicitudIntervencionEntity
{
    public string? FolioSolicitud { get; set; }
    public string? FolioReferencia { get; set; }
    public string? ModuloOrigen { get; set; }
    public Guid? PacienteUuid { get; set; }
    public Guid? SolicitanteUuid { get; set; }
    public string? TipoIntervencion { get; set; }
    public string? Motivo { get; set; }
    public string? Prioridad { get; set; }
    public string? Habitacion { get; set; }
    public string? Cama { get; set; }
    public string? Estado { get; set; }
    public Guid? TrabajadorSocialUuid { get; set; }
    public string? Observaciones { get; set; }
    public DateTime? FechaAtencion { get; set; }
    public DateTime? FechaCreacion { get; set; }
}
