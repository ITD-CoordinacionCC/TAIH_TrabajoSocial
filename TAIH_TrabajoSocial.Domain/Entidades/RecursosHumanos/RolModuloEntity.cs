namespace TAIH_TrabajoSocial.Domain;

// Roles que cada módulo (área) permite.
public class RolModuloEntity
{
    public Guid AreaUuid { get; set; }
    public string? Area { get; set; }
    public string? Rol { get; set; }
}
