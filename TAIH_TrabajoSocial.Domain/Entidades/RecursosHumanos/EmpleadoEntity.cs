namespace TAIH_TrabajoSocial.Domain;

// RH-01 / RH-11: expediente del empleado.
public class EmpleadoEntity
{
    public Guid Uuid { get; set; }
    public string? Nombre { get; set; }
    public string? Curp { get; set; }
    public string? Contacto { get; set; }
    public Guid PuestoUuid { get; set; }
    public string? Puesto { get; set; }
    public string? Rol { get; set; }
    public Guid AreaUuid { get; set; }
    public string? Area { get; set; }
    public string? Especialidad { get; set; }
    public string? CedulaProfesional { get; set; }
    public string? TipoContrato { get; set; }
    public DateTime FechaIngreso { get; set; }
    public DateTime? FechaBaja { get; set; }
    public string? Estado { get; set; }
}
