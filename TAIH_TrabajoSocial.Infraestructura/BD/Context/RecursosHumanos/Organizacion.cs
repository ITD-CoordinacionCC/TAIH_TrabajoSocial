using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Organizacion : IOrganizacionLectura, IOrganizacionEscritura
{
    private readonly DatabaseConfig _db;
    public Organizacion(DatabaseConfig db) => _db = db;

    public Task<List<AreaEntity>> GetAreas(bool? activa)
    {
        var p = new DynamicParameters();
        p.Add("@activa", activa);
        return _db.GetData<AreaEntity>(StoredProcedures.GetAreas, p);
    }

    public Task<List<PuestoEntity>> GetPuestos(bool? activo)
    {
        var p = new DynamicParameters();
        p.Add("@activo", activo);
        return _db.GetData<PuestoEntity>(StoredProcedures.GetPuestos, p);
    }

    public Task<List<PlazaEntity>> GetPlazas(Guid? puesto, Guid? area)
    {
        var p = new DynamicParameters();
        p.Add("@puesto", puesto);
        p.Add("@area", area);
        return _db.GetData<PlazaEntity>(StoredProcedures.GetPlazas, p);
    }

    public Task<List<CatalogoEntity>> GetRoles()
        => _db.GetData<CatalogoEntity>(StoredProcedures.GetRoles);

    public Task<List<RolModuloEntity>> GetRolesPorModulo(Guid? area)
    {
        var p = new DynamicParameters();
        p.Add("@area", area);
        return _db.GetData<RolModuloEntity>(StoredProcedures.GetRolesPorModulo, p);
    }

    public Task<RespuestaEntity?> RegistrarArea(RegistrarAreaCommand area)
    {
        var p = new DynamicParameters();
        p.Add("@nombre", area.Nombre);
        p.Add("@tipo", area.Tipo);
        p.Add("@area_padre", area.AreaPadre);
        p.Add("@jefe", area.Jefe);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostArea, p);
    }

    public Task<RespuestaEntity?> ActualizarArea(ActualizarAreaCommand area)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", area.Uuid);
        p.Add("@nombre", area.Nombre);
        p.Add("@tipo", area.Tipo);
        p.Add("@area_padre", area.AreaPadre);
        p.Add("@jefe", area.Jefe);
        p.Add("@activa", area.Activa);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PatchArea, p);
    }

    public Task<RespuestaEntity?> RegistrarPuesto(RegistrarPuestoCommand puesto)
    {
        var p = new DynamicParameters();
        p.Add("@nombre", puesto.Nombre);
        p.Add("@rol", puesto.Rol);
        p.Add("@descripcion", puesto.Descripcion);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostPuesto, p);
    }

    public Task<RespuestaEntity?> ActualizarPuesto(ActualizarPuestoCommand puesto)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", puesto.Uuid);
        p.Add("@nombre", puesto.Nombre);
        p.Add("@rol", puesto.Rol);
        p.Add("@descripcion", puesto.Descripcion);
        p.Add("@activo", puesto.Activo);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PatchPuesto, p);
    }

    public Task<RespuestaEntity?> RegistrarPlazas(RegistrarPlazasCommand plazas)
    {
        var p = new DynamicParameters();
        p.Add("@puesto", plazas.Puesto);
        p.Add("@area", plazas.Area);
        p.Add("@cantidad", plazas.Cantidad);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostPlazas, p);
    }

    public Task<RespuestaEntity?> RegistrarRol(RegistrarRolCommand rol)
    {
        var p = new DynamicParameters();
        p.Add("@nombre", rol.Nombre);
        p.Add("@descripcion", rol.Descripcion);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostRol, p);
    }

    public Task<RespuestaEntity?> AsignarRolModulo(AsignarRolModuloCommand asignacion)
    {
        var p = new DynamicParameters();
        p.Add("@area", asignacion.Area);
        p.Add("@rol", asignacion.Rol);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostRolModulo, p);
    }
}
