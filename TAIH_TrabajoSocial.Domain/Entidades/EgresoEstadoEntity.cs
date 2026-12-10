namespace TAIH_TrabajoSocial.Domain;

// CU-44 — estado del egreso social de un paciente (lo consulta Piso).
public class EgresoEstadoEntity
{
    public int IdPaciente { get; set; }
    public Guid Uuid { get; set; }
    public string? Estado { get; set; }
    public string? Pendientes { get; set; }
    public DateTime? FechaProbableAlta { get; set; }
}
