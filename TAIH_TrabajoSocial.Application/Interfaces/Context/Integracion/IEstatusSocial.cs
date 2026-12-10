using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-41: servicio que Trabajo Social expone (get_estatus_social). Solo lectura.
public interface IEstatusSocial
{
    Task<EstatusSocialEntity?> Get(int idPaciente);
}
