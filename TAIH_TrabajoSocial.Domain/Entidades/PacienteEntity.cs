namespace TAIH_TrabajoSocial.Domain;

public class PacienteEntity
{
    public int IdPaciente { get; set; }
    public string? Nombre { get; set; }
    public string? Curp { get; set; }
    public DateTime? FechaNacimiento { get; set; }
    public string? Sexo { get; set; }
    public DateTime? FechaSincronizacion { get; set; }
}
