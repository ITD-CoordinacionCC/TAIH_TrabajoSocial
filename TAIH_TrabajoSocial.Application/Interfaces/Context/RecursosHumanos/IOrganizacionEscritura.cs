using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IOrganizacionEscritura
{
    Task<RespuestaEntity?> RegistrarArea(RegistrarAreaCommand area);
    Task<RespuestaEntity?> ActualizarArea(ActualizarAreaCommand area);
    Task<RespuestaEntity?> RegistrarPuesto(RegistrarPuestoCommand puesto);
    Task<RespuestaEntity?> ActualizarPuesto(ActualizarPuestoCommand puesto);
    Task<RespuestaEntity?> RegistrarPlazas(RegistrarPlazasCommand plazas);
    Task<RespuestaEntity?> RegistrarRol(RegistrarRolCommand rol);
    Task<RespuestaEntity?> AsignarRolModulo(AsignarRolModuloCommand asignacion);
}
