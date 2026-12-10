using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Lecturas de empleados (réplica). Separadas de las escrituras (ISP + CQRS).
public interface IEmpleadosLectura
{
    Task<List<EmpleadoEntity>> Get(Guid? area, string? estado);
    Task<EmpleadoEntity?> GetPorUuid(Guid uuid);
    Task<PersonalEntity?> GetPersonal(Guid uuid);
    Task<List<PersonalRolEntity>> GetPersonalPorRol(string? rol);   // Piso: GET /api/personal?rol=
    Task<List<PersonalModuloEntity>> GetPorModulo(Guid area);
    Task<ValidacionPersonalEntity?> Validar(Guid empleado, Guid? area);
    Task<List<MovimientoEntity>> GetMovimientos(Guid empleado);
    Task<List<TrabajadorSocialEntity>> GetTrabajadoresSociales(DateTime fecha);
}
