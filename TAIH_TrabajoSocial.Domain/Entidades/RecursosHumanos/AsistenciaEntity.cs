namespace TAIH_TrabajoSocial.Domain;

// RH-04: registro de entrada/salida con horas trabajadas.
public class AsistenciaEntity
{
    public Guid EmpleadoUuid { get; set; }
    public string? Empleado { get; set; }
    public string? Area { get; set; }
    public DateTime Fecha { get; set; }
    public TimeSpan? HoraEntrada { get; set; }
    public TimeSpan? HoraSalida { get; set; }
    public string? Estado { get; set; }
    public decimal HorasTrabajadas { get; set; }
}
