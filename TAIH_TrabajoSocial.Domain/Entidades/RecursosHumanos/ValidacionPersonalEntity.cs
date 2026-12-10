namespace TAIH_TrabajoSocial.Domain;

// RH-12: un usuario está autorizado si es personal activo del área solicitada.
public class ValidacionPersonalEntity
{
    public Guid Uuid { get; set; }
    public string? Nombre { get; set; }
    public string? Rol { get; set; }
    public Guid? AreaUuid { get; set; }
    public string? Area { get; set; }
    public bool EsActivo { get; set; }
    public bool PerteneceArea { get; set; }

    public bool Autorizado => EsActivo && PerteneceArea;
}
