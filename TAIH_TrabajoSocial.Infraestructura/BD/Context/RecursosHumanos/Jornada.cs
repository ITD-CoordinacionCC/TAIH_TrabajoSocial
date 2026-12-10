using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Jornada : IJornadaLectura, IJornadaEscritura
{
    private readonly DatabaseConfig _db;
    public Jornada(DatabaseConfig db) => _db = db;

    public Task<List<TurnoEntity>> GetTurnos()
        => _db.GetData<TurnoEntity>(StoredProcedures.GetTurnos);

    public Task<List<AsignacionTurnoEntity>> GetRolTurnos(ObtenerRolTurnosQuery filtro)
    {
        var p = new DynamicParameters();
        p.Add("@area", filtro.Area);
        p.Add("@empleado", filtro.Empleado);
        p.Add("@fecha_inicio", filtro.FechaInicio.Date);
        p.Add("@fecha_fin", filtro.FechaFin.Date);
        return _db.GetData<AsignacionTurnoEntity>(StoredProcedures.GetRolTurnos, p);
    }

    public Task<List<AsistenciaEntity>> GetAsistencia(ObtenerAsistenciaQuery filtro)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", filtro.Empleado);
        p.Add("@area", filtro.Area);
        p.Add("@fecha_inicio", filtro.FechaInicio.Date);
        p.Add("@fecha_fin", filtro.FechaFin.Date);
        return _db.GetData<AsistenciaEntity>(StoredProcedures.GetAsistencia, p);
    }

    public Task<List<IncidenciaEntity>> GetIncidencias(Guid? empleado, string? estado)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", empleado);
        p.Add("@estado", estado);
        return _db.GetData<IncidenciaEntity>(StoredProcedures.GetIncidencias, p);
    }

    public Task<RespuestaEntity?> AsignarTurno(AsignarTurnoCommand asignacion)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", asignacion.Empleado);
        p.Add("@turno", asignacion.Turno);
        p.Add("@area", asignacion.Area);
        p.Add("@fecha", asignacion.Fecha.Date);
        p.Add("@es_guardia", asignacion.EsGuardia);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostAsignacionTurno, p);
    }

    public Task<RespuestaEntity?> RegistrarAsistencia(RegistrarAsistenciaCommand registro)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", registro.Empleado);
        p.Add("@fecha", registro.Fecha.Date);
        p.Add("@hora", registro.Hora);
        p.Add("@tipo", registro.Tipo);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostAsistencia, p);
    }

    public Task<RespuestaEntity?> RegistrarIncidencia(RegistrarIncidenciaCommand incidencia)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", incidencia.Empleado);
        p.Add("@tipo", incidencia.Tipo);
        p.Add("@fecha_inicio", incidencia.FechaInicio.Date);
        p.Add("@fecha_fin", incidencia.FechaFin.Date);
        p.Add("@motivo", incidencia.Motivo);
        p.Add("@documento", incidencia.Documento);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostIncidencia, p);
    }

    public Task<RespuestaEntity?> ResolverIncidencia(Guid uuid, string estado)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        p.Add("@estado", estado);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PatchIncidencia, p);
    }
}
