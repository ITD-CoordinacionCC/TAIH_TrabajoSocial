namespace TAIH_TrabajoSocial.Domain;

// RH-03: área o servicio dentro del organigrama.
public class AreaEntity
{
    public Guid Uuid { get; set; }
    public string? Nombre { get; set; }
    public string? Tipo { get; set; }
    public Guid? AreaPadreUuid { get; set; }
    public string? AreaPadre { get; set; }
    public Guid? JefeUuid { get; set; }
    public string? Jefe { get; set; }
    public bool Activa { get; set; }
    public int PersonalActivo { get; set; }
}
