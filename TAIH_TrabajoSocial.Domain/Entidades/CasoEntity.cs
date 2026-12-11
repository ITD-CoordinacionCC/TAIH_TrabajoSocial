namespace TAIH_TrabajoSocial.Domain;

public class CasoEntity
{
    public Guid Uuid { get; set; }
    public int IdPaciente { get; set; }
    public string? Episodio { get; set; }
    public string? Estado { get; set; }
    public bool EsMedicoLegal { get; set; }
    public Guid? Responsable { get; set; }
    public DateTime FechaApertura { get; set; }
    public DateTime? FechaCierre { get; set; }

    // Datos del paciente (para mostrarlos al buscar caso).
    public string? PacienteNombre { get; set; }
    public string? PacienteCurp { get; set; }
    public DateTime? PacienteFechaNacimiento { get; set; }
    public string? PacienteSexo { get; set; }
    public string? DerechohabienciaInstitucion { get; set; }
    public string? DerechohabienciaEstado { get; set; }
}
