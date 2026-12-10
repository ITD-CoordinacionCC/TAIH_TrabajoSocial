namespace TAIH_TrabajoSocial.Domain;

// QX-05: datos de una persona del personal que exponemos a Quirófano.
public class PersonalEntity
{
    public Guid PersonalUuid { get; set; }
    public string? NombreCompleto { get; set; }
    public string? Puesto { get; set; }
    public string? Especialidad { get; set; }
    public string? CedulaProfesional { get; set; }
    public string? Turno { get; set; }
    public bool Activo { get; set; }
}
