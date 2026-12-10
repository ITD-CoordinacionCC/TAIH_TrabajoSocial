using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Personal : IPersonal
{
    private readonly DatabaseConfig _db;
    public Personal(DatabaseConfig db) => _db = db;

    public Task<PersonalDto?> GetPorUuid(Guid uuid)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        return _db.GetSingleData<PersonalDto>("get_personal_x_uuid", p);
    }
}
