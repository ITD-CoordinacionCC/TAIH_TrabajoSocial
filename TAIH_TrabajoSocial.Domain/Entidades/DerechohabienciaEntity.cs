namespace TAIH_TrabajoSocial.Domain;

public class DerechohabienciaEntity
{
    public Guid Uuid { get; set; }
    public int IdPaciente { get; set; }
    public string? Institucion { get; set; }
    public string? NumeroAfiliacion { get; set; }
    public string? Estado { get; set; }
    public DateTime FechaRegistro { get; set; }
}
