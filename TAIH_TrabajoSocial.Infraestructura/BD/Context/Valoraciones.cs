using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Valoraciones : IValoraciones
{
    private readonly DatabaseConfig _db;
    public Valoraciones(DatabaseConfig db) => _db = db;

    public Task<RespuestaEntity?> Post(Guid caso, string tipo, string? condicionesFamiliares,
                                       string? condicionesSociales, string? condicionesCulturales, Guid? empleado)
    {
        var p = new DynamicParameters();
        p.Add("@caso", caso);
        p.Add("@tipo", tipo);
        p.Add("@condiciones_familiares", condicionesFamiliares);
        p.Add("@condiciones_sociales", condicionesSociales);
        p.Add("@condiciones_culturales", condicionesCulturales);
        p.Add("@empleado", empleado);
        return _db.GetSingleData<RespuestaEntity>("post_valoracion", p);
    }
}
