namespace TAIH_TrabajoSocial.Domain;

// CU-45: trabajadores sociales con su turno y guardia del día.
public class TrabajadorSocialEntity
{
    public Guid Uuid { get; set; }
    public string? Nombre { get; set; }
    public string? Puesto { get; set; }
    public string? Contacto { get; set; }
    public string? Estado { get; set; }
    public string? Turno { get; set; }
    public bool DeGuardia { get; set; }
}
