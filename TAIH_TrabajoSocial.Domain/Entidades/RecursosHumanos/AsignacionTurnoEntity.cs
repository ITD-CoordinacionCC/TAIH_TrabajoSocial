namespace TAIH_TrabajoSocial.Domain;

// RH-05: rol de turnos y guardias publicado.
public class AsignacionTurnoEntity
{
    public Guid Uuid { get; set; }
    public Guid EmpleadoUuid { get; set; }
    public string? Empleado { get; set; }
    public string? Turno { get; set; }
    public TimeSpan HoraInicio { get; set; }
    public TimeSpan HoraFin { get; set; }
    public string? Area { get; set; }
    public DateTime Fecha { get; set; }
    public bool EsGuardia { get; set; }
}
