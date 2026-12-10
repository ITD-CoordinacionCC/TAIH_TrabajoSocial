namespace TAIH_TrabajoSocial.Domain;

// Consulta Externa ENV-002: cuerpo que recibimos.
public class CanalizacionRequest
{
    public Guid? Clave { get; set; }                 // idempotency key del emisor
    public Guid ClavePaciente { get; set; }          // uuid del paciente (Expediente)
    public string? ServicioOrigen { get; set; }
    public string? Motivo { get; set; }
    public DiagnosticoDto? Diagnostico { get; set; }
    public string? Prioridad { get; set; }           // ORDINARIA / PREFERENTE / URGENTE
    public MedicoDto? Medico { get; set; }
    public DateTime? FechaReferencia { get; set; }
}

public class DiagnosticoDto
{
    public string? CodigoCie10 { get; set; }
    public string? Descripcion { get; set; }
}

public class MedicoDto
{
    public string? Nombre { get; set; }
    public string? CedulaProfesional { get; set; }
}

// Respuesta 201 de la canalización.
public class CanalizacionResultDto
{
    public Guid? FolioSolicitud { get; set; }
    public string? Estado { get; set; }
    public DateTime FechaSolicitud { get; set; }
}
