using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Consumo hacia Piso Hospitalario: ubicación/servicio/cama del paciente (CU-03/CU-06).
public interface IPisoClient
{
    Task<List<HospitalizacionDto>> ObtenerUbicacion(Guid pacienteUuid);
}
