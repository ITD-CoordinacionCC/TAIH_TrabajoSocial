namespace TAIH_TrabajoSocial.Domain;

// RH-10: personal activo de un servicio (lo consultan los demás módulos).
public class PersonalModuloEntity
{
    public Guid Uuid { get; set; }
    public string? Nombre { get; set; }
    public string? Puesto { get; set; }
    public string? Rol { get; set; }
    public string? Estado { get; set; }
}
