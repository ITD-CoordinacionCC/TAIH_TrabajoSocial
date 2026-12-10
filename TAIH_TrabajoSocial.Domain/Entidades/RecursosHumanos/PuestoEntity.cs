namespace TAIH_TrabajoSocial.Domain;

// RH-02: puesto con su rol de acceso y disponibilidad de plazas.
public class PuestoEntity
{
    public Guid Uuid { get; set; }
    public string? Nombre { get; set; }
    public string? Rol { get; set; }
    public string? Descripcion { get; set; }
    public bool Activo { get; set; }
    public int PlazasTotales { get; set; }
    public int PlazasLibres { get; set; }
}
