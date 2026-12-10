namespace TAIH_TrabajoSocial.Domain;

// CU-14 — una línea del historial del caso (apertura, valoración, estudio, orientación, cierre).
public class HistorialEventoEntity
{
    public DateTime Fecha { get; set; }
    public string? Tipo { get; set; }
    public string? Detalle { get; set; }
}
