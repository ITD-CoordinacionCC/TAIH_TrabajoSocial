namespace TAIH_TrabajoSocial.Domain;

// CU-36 — programación quirúrgica que expone Quirófano.
public class ProgramacionQuirurgicaDto
{
    public int IdPaciente { get; set; }
    public DateTime Fecha { get; set; }
    public string? Procedimiento { get; set; }
    public string? Requisitos { get; set; }
}
