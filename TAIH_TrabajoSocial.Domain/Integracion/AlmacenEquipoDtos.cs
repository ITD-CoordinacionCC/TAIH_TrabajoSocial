namespace TAIH_TrabajoSocial.Domain;

// Integración con Almacén para equipo de egreso (CU-18/CU-19). PROVISIONAL:
// basado en lo acordado; se ajusta cuando Almacén mande su contrato de rutas/campos.

// TS -> Almacén: solicitar equipo para el egreso del paciente.
public class SolicitudEquipoRequest
{
    public Guid PacienteUuid { get; set; }
    public string? FolioReferencia { get; set; }      // "TS-...", evita duplicados
    public string? TipoEquipo { get; set; }           // OXIGENO, RESPIRADOR, CAMA, SILLA_RUEDAS...
    public int Cantidad { get; set; } = 1;
    public Guid? IndicadoPor { get; set; }            // personalUuid clínico que lo indica
    public DateTime? FechaRequerida { get; set; }
    public string? Observaciones { get; set; }
}

// Respuesta al crear: el folio de Almacén que guardamos en el plan de egreso.
public class SolicitudEquipoCreadaDto
{
    public string? FolioSolicitud { get; set; }
    public string? Estado { get; set; }               // SOLICITADO al crear
}

// Estado que consultamos para marcar el apoyo como entregado/pendiente.
public class EstadoEquipoDto
{
    public string? FolioSolicitud { get; set; }
    public string? Estado { get; set; }               // SOLICITADO/AUTORIZADO/ENTREGADO/PENDIENTE/DEVUELTO/RECHAZADO
    public string? NumeroInventario { get; set; }
    public string? RecibidoPor { get; set; }
    public DateTime? FechaEntrega { get; set; }
    public DateTime? FechaPrevistaDevolucion { get; set; }
    public string? Motivo { get; set; }               // motivo de pendiente o rechazo
}
