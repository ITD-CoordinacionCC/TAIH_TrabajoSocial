using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Cliente hacia Expediente Clínico (http://localhost:5104).
public interface IExpedienteClient
{
    Task<ExpedientePacienteDto?> ObtenerPaciente(Guid pacienteUuid);          // CU-32
    Task<Guid?> EnviarNotaSocial(NotaSocialRequest nota);                     // devuelve folioDocumento
}
