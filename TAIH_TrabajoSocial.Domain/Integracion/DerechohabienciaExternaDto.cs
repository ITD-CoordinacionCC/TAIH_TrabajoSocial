namespace TAIH_TrabajoSocial.Domain;

// Contrato que EXPONEMOS a otros módulos (Farmacia/Almacén) para validar derechohabiencia.
// pacienteId es el UUID de Expediente; por dentro seguimos trabajando con INT.
public class DerechohabienciaExternaDto
{
    public Guid PacienteId { get; set; }
    public string? Institucion { get; set; }
    public string? NumeroAfiliacion { get; set; }
    public string? Estado { get; set; }
    public Guid? EstudioSocioeconomicoId { get; set; }   // "cédula de trabajo social"
    public string? FechaVencimiento { get; set; }        // yyyy-MM-dd
}
