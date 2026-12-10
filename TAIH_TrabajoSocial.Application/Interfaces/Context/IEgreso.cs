using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IEgreso
{
    Task<EgresoEstadoEntity?> GetEstadoPorPaciente(int idPaciente);   // CU-44
}
