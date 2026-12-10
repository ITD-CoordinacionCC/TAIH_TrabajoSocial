using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

// Implementa lectura y escritura; RepositoryRead/Write deciden la conexión (réplica o primaria).
public class Empleados : IEmpleadosLectura, IEmpleadosEscritura
{
    private readonly DatabaseConfig _db;
    public Empleados(DatabaseConfig db) => _db = db;

    public Task<List<EmpleadoEntity>> Get(Guid? area, string? estado)
    {
        var p = new DynamicParameters();
        p.Add("@area", area);
        p.Add("@estado", estado);
        return _db.GetData<EmpleadoEntity>(StoredProcedures.GetEmpleado, p);
    }

    public Task<EmpleadoEntity?> GetPorUuid(Guid uuid)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        return _db.GetSingleData<EmpleadoEntity>(StoredProcedures.GetEmpleado, p);
    }

    public Task<PersonalEntity?> GetPersonal(Guid uuid)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        return _db.GetSingleData<PersonalEntity>(StoredProcedures.GetPersonalPorUuid, p);
    }

    public Task<List<PersonalRolEntity>> GetPersonalPorRol(string? rol)
    {
        var p = new DynamicParameters();
        p.Add("@rol", rol);
        return _db.GetData<PersonalRolEntity>(StoredProcedures.GetPersonalPorRol, p);
    }

    public Task<List<PersonalModuloEntity>> GetPorModulo(Guid area)
    {
        var p = new DynamicParameters();
        p.Add("@area", area);
        return _db.GetData<PersonalModuloEntity>(StoredProcedures.GetPersonalPorModulo, p);
    }

    public Task<ValidacionPersonalEntity?> Validar(Guid empleado, Guid? area)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", empleado);
        p.Add("@area", area);
        return _db.GetSingleData<ValidacionPersonalEntity>(StoredProcedures.GetValidarPersonal, p);
    }

    public Task<List<MovimientoEntity>> GetMovimientos(Guid empleado)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", empleado);
        return _db.GetData<MovimientoEntity>(StoredProcedures.GetMovimientos, p);
    }

    public Task<List<TrabajadorSocialEntity>> GetTrabajadoresSociales(DateTime fecha)
    {
        var p = new DynamicParameters();
        p.Add("@fecha", fecha.Date);
        return _db.GetData<TrabajadorSocialEntity>(StoredProcedures.GetTrabajadoresSociales, p);
    }

    public Task<RespuestaEntity?> Alta(AltaEmpleadoCommand empleado)
    {
        var p = new DynamicParameters();
        p.Add("@nombre", empleado.Nombre);
        p.Add("@curp", empleado.Curp);
        p.Add("@contacto", empleado.Contacto);
        p.Add("@puesto", empleado.Puesto);
        p.Add("@area", empleado.Area);
        p.Add("@tipo_contrato", empleado.TipoContrato);
        p.Add("@fecha_ingreso", empleado.FechaIngreso.Date);
        p.Add("@especialidad", empleado.Especialidad);
        p.Add("@cedula_profesional", empleado.CedulaProfesional);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostEmpleado, p);
    }

    public Task<RespuestaEntity?> Actualizar(ActualizarEmpleadoCommand empleado)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", empleado.Uuid);
        p.Add("@nombre", empleado.Nombre);
        p.Add("@curp", empleado.Curp);
        p.Add("@contacto", empleado.Contacto);
        p.Add("@tipo_contrato", empleado.TipoContrato);
        p.Add("@especialidad", empleado.Especialidad);
        p.Add("@cedula_profesional", empleado.CedulaProfesional);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PatchEmpleado, p);
    }

    public Task<RespuestaEntity?> Baja(BajaEmpleadoCommand baja)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", baja.Uuid);
        p.Add("@motivo", baja.Motivo);
        p.Add("@fecha_baja", baja.FechaBaja?.Date);
        p.Add("@forzar", baja.Forzar);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostBajaEmpleado, p);
    }

    public Task<RespuestaEntity?> RegistrarMovimiento(RegistrarMovimientoCommand movimiento)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", movimiento.Empleado);
        p.Add("@puesto", movimiento.Puesto);
        p.Add("@area", movimiento.Area);
        p.Add("@fecha_vigencia", movimiento.FechaVigencia.Date);
        p.Add("@motivo", movimiento.Motivo);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostMovimiento, p);
    }
}
