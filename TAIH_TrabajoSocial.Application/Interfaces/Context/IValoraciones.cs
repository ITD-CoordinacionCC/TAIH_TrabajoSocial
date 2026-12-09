using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IValoraciones
{
    Task<RespuestaEntity?> Post(Guid caso, string tipo, string? condicionesFamiliares,
                                string? condicionesSociales, string? condicionesCulturales, Guid? empleado);
}
