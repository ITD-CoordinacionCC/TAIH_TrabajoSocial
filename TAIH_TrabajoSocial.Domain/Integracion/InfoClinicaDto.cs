namespace TAIH_TrabajoSocial.Domain;

// CU-33 — información clínica mínima que expone Expediente Clínico.
public class InfoClinicaDto
{
    public int IdPaciente { get; set; }
    public string? Diagnostico { get; set; }
    public string? Pronostico { get; set; }
    public string? TratamientoFuturo { get; set; }
    public bool? Discapacidad { get; set; }
}
