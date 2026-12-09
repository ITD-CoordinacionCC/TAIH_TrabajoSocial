namespace TAIH_TrabajoSocial.Domain;

public class SolicitudEntity
{
    public Guid Uuid { get; set; }
    public int IdPaciente { get; set; }
    public string? ModuloOrigen { get; set; }
    public string? Servicio { get; set; }
    public string? Motivo { get; set; }
    public string? Prioridad { get; set; }
    public string? Estado { get; set; }
    public Guid? EmpleadoAsignado { get; set; }
    public DateTime FechaRecepcion { get; set; }
}
