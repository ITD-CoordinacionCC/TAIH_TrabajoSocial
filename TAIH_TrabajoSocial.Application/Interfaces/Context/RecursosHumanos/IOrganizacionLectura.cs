using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Lecturas de la estructura organizacional: áreas, puestos, plazas y roles.
public interface IOrganizacionLectura
{
    Task<List<AreaEntity>> GetAreas(bool? activa);
    Task<List<PuestoEntity>> GetPuestos(bool? activo);
    Task<List<PlazaEntity>> GetPlazas(Guid? puesto, Guid? area);
    Task<List<CatalogoEntity>> GetRoles();
    Task<List<RolModuloEntity>> GetRolesPorModulo(Guid? area);
}
