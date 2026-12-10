namespace TAIH_TrabajoSocial.Domain;

// QX-06 (Quirófano): identidad del paciente. consentimientos va vacío (no es de TS).
public class IdentidadConsentimientoDto
{
    public Guid PacienteUuid { get; set; }
    public string? NombreCompleto { get; set; }
    public string? Curp { get; set; }
    public List<object> Consentimientos { get; set; } = new();
}
