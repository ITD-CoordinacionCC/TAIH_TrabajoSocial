using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Solicitudes : ISolicitudes
{
    private readonly DatabaseConfig _db;
    public Solicitudes(DatabaseConfig db) => _db = db;

    public Task<List<SolicitudEntity>> Get(string? estado, Guid? uuid)
    {
        var p = new DynamicParameters();
        p.Add("@estado", estado);
        p.Add("@uuid", uuid);
        return _db.GetData<SolicitudEntity>("get_solicitudes", p);
    }

    public Task<List<SolicitudEntity>> GetBandeja(Guid empleado)
    {
        var p = new DynamicParameters();
        p.Add("@empleado", empleado);
        return _db.GetData<SolicitudEntity>("get_bandeja_x_empleado", p);
    }

    public Task<RespuestaEntity?> Post(int idPaciente, string moduloOrigen, string? servicio, string? motivo,
                                       string prioridad, string? solicitante, string? ubicacion)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        p.Add("@modulo_origen", moduloOrigen);
        p.Add("@servicio", servicio);
        p.Add("@motivo", motivo);
        p.Add("@prioridad", prioridad);
        p.Add("@solicitante", solicitante);
        p.Add("@ubicacion", ubicacion);
        return _db.GetSingleData<RespuestaEntity>("post_solicitud", p);
    }

    public Task<RespuestaEntity?> Patch(Guid uuid, string? estado, Guid? empleado, string? respuesta)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        p.Add("@estado", estado);
        p.Add("@empleado", empleado);
        p.Add("@respuesta", respuesta);
        return _db.GetSingleData<RespuestaEntity>("patch_solicitud", p);
    }

    // ENV-002 — canalización desde Consulta Externa
    public Task<RespuestaEntity?> PostCanalizacion(Guid clavePaciente, string? servicioOrigen,
                                                   string? motivo, string? prioridad)
    {
        var p = new DynamicParameters();
        p.Add("@clave_paciente", clavePaciente);
        p.Add("@servicio_origen", servicioOrigen);
        p.Add("@motivo", motivo);
        p.Add("@prioridad", prioridad);
        return _db.GetSingleData<RespuestaEntity>("post_canalizacion", p);
    }
}
