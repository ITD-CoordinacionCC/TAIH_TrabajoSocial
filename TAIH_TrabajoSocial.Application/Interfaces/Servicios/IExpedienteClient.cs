using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Cliente hacia Expediente Clínico (http://localhost:5104).
public interface IExpedienteClient
{
    Task<ExpedientePacienteDto?> ObtenerPaciente(Guid pacienteUuid);          // CU-32
    Task<string?> EnviarNotaSocial(NotaSocialRequest nota);                   // devuelve folioDocumento (texto, ej. EXP-2026-000017)
}
