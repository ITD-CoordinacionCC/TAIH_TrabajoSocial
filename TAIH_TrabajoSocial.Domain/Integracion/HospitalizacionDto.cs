namespace TAIH_TrabajoSocial.Domain;

// Ubicación del paciente en Piso Hospitalario (lo consumimos de ellos, CU-03/CU-06).
// GET {piso}/api/hospitalizaciones?pacienteUuid=...  -> lista (vacía si no está internado).
public class HospitalizacionDto
{
    public string? FolioHospitalizacion { get; set; }
    public string? FolioReserva { get; set; }
    public Guid PacienteUuid { get; set; }
    public string? Servicio { get; set; }        // HOSPITALIZACION / RECUPERACION_QUIRURGICA
    public string? Habitacion { get; set; }
    public string? Cama { get; set; }
    public DateTime? FechaIngreso { get; set; }   // local sin zona
    public string? Estado { get; set; }           // HOSPITALIZADO, etc.
}
