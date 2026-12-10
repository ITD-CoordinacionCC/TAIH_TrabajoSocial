namespace TAIH_TrabajoSocial.Domain;

// Datos de una persona del personal que exponemos a Quirófano (QX-05).
public class PersonalDto
{
    public Guid PersonalUuid { get; set; }
    public string? NombreCompleto { get; set; }
    public string? Puesto { get; set; }
    public string? Especialidad { get; set; }
    public string? CedulaProfesional { get; set; }
    public string? Turno { get; set; }
    public bool Activo { get; set; }
}
