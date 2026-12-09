using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IDerechohabiencia
{
    Task<List<DerechohabienciaEntity>> Get(int idPaciente);
    Task<RespuestaEntity?> Post(int idPaciente, string institucion, string? numeroAfiliacion, string estado, Guid? empleado);
}
