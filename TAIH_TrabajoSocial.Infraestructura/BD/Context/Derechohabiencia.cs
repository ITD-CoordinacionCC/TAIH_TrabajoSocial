using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Derechohabiencia : IDerechohabiencia
{
    private readonly DatabaseConfig _db;
    public Derechohabiencia(DatabaseConfig db) => _db = db;

    public Task<List<DerechohabienciaEntity>> Get(int idPaciente)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        return _db.GetData<DerechohabienciaEntity>("get_derechohabiencia", p);
    }

    // Contrato Farmacia/Almacén: por UUID de paciente (Expediente).
    public Task<DerechohabienciaExternaDto?> GetExternaPorUuid(Guid uuidExpediente)
    {
        var p = new DynamicParameters();
        p.Add("@uuid_expediente", uuidExpediente);
        return _db.GetSingleData<DerechohabienciaExternaDto>("get_derechohabiencia_x_uuid", p);
    }

    public Task<RespuestaEntity?> Post(int idPaciente, string institucion, string? numeroAfiliacion, string estado, Guid? empleado)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        p.Add("@institucion", institucion);
        p.Add("@numero_afiliacion", numeroAfiliacion);
        p.Add("@estado", estado);
        p.Add("@empleado", empleado);
        return _db.GetSingleData<RespuestaEntity>("post_derechohabiencia", p);
    }
}
