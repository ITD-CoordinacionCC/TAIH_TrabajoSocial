namespace TAIH_TrabajoSocial.Domain;

// Expediente: cada renglón de GET /api/derechohabiencias?curp=&numeroAfiliacion=
public class DerechohabienciaVigenciaDto
{
    public string? NumeroAfiliacion { get; set; }
    public string? Curp { get; set; }
    public string? Tipo { get; set; }           // TITULAR / PENSIONADO / BENEFICIARIO
    public bool Vigente { get; set; }
    public string? VigenteHasta { get; set; }   // yyyy-MM-dd
    public string? ClinicaAdscripcion { get; set; }
}
