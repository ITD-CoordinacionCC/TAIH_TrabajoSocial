namespace TAIH_TrabajoSocial.Domain;

// RH-02: plazas agrupadas por puesto y área.
public class PlazaEntity
{
    public Guid PuestoUuid { get; set; }
    public string? Puesto { get; set; }
    public Guid AreaUuid { get; set; }
    public string? Area { get; set; }
    public int Total { get; set; }
    public int Ocupadas { get; set; }
    public int Libres { get; set; }
}
