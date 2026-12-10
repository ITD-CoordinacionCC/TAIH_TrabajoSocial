using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class EstatusSocial : IEstatusSocial
{
    private readonly DatabaseConfig _db;
    public EstatusSocial(DatabaseConfig db) => _db = db;

    public Task<EstatusSocialEntity?> Get(int idPaciente)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        return _db.GetSingleData<EstatusSocialEntity>(StoredProcedures.GetEstatusSocial, p);
    }
}
