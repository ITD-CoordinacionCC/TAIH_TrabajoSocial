namespace TAIH_TrabajoSocial.Domain;

// CU-37 a CU-40: aviso recibido de otro módulo.
public class EventoRecibidoEntity
{
    public Guid Uuid { get; set; }
    public int IdPaciente { get; set; }
    public string? Paciente { get; set; }
    public string? Tipo { get; set; }
    public string? ModuloOrigen { get; set; }
    public DateTime Fecha { get; set; }
    public bool Procesado { get; set; }
}
