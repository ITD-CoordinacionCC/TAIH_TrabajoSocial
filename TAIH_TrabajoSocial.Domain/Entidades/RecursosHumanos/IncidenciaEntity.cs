namespace TAIH_TrabajoSocial.Domain;

// RH-06: faltas, permisos, vacaciones e incapacidades.
public class IncidenciaEntity
{
    public Guid Uuid { get; set; }
    public Guid EmpleadoUuid { get; set; }
    public string? Empleado { get; set; }
    public string? Tipo { get; set; }
    public DateTime FechaInicio { get; set; }
    public DateTime FechaFin { get; set; }
    public string? Motivo { get; set; }
    public string? Documento { get; set; }
    public string? Estado { get; set; }
}
