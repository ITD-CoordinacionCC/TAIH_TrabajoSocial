namespace TAIH_TrabajoSocial.Domain;

// CU-32 — datos del paciente que viven en Expediente Clínico (no en nuestro módulo).
public class PacienteExternoDto
{
    public int IdPaciente { get; set; }
    public string? Nombre { get; set; }
    public string? Curp { get; set; }
    public string? Contacto { get; set; }
}
