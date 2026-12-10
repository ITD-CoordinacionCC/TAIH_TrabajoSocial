namespace TAIH_TrabajoSocial.Domain;

// CU-41: resumen social que Trabajo Social expone a los demás módulos.
// "Sin registro" no es error: TieneRegistro = false.
public class EstatusSocialEntity
{
    public Guid? Caso { get; set; }
    public string? EstadoCaso { get; set; }
    public bool EsMedicoLegal { get; set; }
    public string? Responsable { get; set; }
    public string? ResponsableContacto { get; set; }
    public string? NivelSocioeconomico { get; set; }
    public string? EstadoEstudio { get; set; }
    public string? DerechohabienciaInstitucion { get; set; }
    public string? DerechohabienciaEstado { get; set; }
    public int BanderasRiesgo { get; set; }
    public string? FamiliarResponsable { get; set; }

    public bool TieneRegistro => Caso.HasValue;
}
