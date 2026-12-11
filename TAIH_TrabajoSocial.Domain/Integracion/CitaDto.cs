namespace TAIH_TrabajoSocial.Domain;

// CU-35 — cita del paciente que expone Consulta Externa.
public class CitaDto
{
    public int IdPaciente { get; set; }
    public DateTime Fecha { get; set; }
    public string? Especialidad { get; set; }
    public bool Asistio { get; set; }
    public string? Estado { get; set; }   // estado de la cita en Consulta Externa (AGENDADA, ATENDIDA, CANCELADA...)
}
