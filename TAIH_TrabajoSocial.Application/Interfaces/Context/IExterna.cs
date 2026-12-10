using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Lecturas de los endpoints que EXPONEMOS a otros módulos (identidad, derechohabiencias, pacientes).
public interface IExterna
{
    Task<IdentidadConsentimientoDto?> GetIdentidad(Guid uuid);                               // QX-06
    Task<List<DerechohabienciaVigenciaDto>> GetDerechohabiencias(string? curp, string? numeroAfiliacion); // Expediente
    Task<PacienteExternoVigenciaDto?> GetPacientePorCurp(string curp);                        // ENV-001
    Task<PacienteExternoVigenciaDto?> GetPacientePorClave(Guid clave);                         // ENV-001
}
