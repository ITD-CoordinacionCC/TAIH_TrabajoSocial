namespace TAIH_TrabajoSocial.Domain;

// RH-09: historial de cambios de puesto o área (incluye la baja).
public class MovimientoEntity
{
    public Guid EmpleadoUuid { get; set; }
    public string? Empleado { get; set; }
    public string? PuestoAnterior { get; set; }
    public string? PuestoNuevo { get; set; }
    public string? AreaAnterior { get; set; }
    public string? AreaNueva { get; set; }
    public DateTime FechaVigencia { get; set; }
    public string? Motivo { get; set; }
}
