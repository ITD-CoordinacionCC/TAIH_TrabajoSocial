using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Estudios : IEstudios
{
    private readonly DatabaseConfig _db;
    public Estudios(DatabaseConfig db) => _db = db;

    public Task<RespuestaEntity?> Post(Guid caso, string nivel, decimal? ingresoFamiliar, int? dependientes,
                                       string? vivienda, string? ocupacion, bool esProvisional, Guid? empleado)
    {
        var p = new DynamicParameters();
        p.Add("@caso", caso);
        p.Add("@nivel", nivel);
        p.Add("@ingreso_familiar", ingresoFamiliar);
        p.Add("@dependientes", dependientes);
        p.Add("@vivienda", vivienda);
        p.Add("@ocupacion", ocupacion);
        p.Add("@es_provisional", esProvisional);
        p.Add("@empleado", empleado);
        return _db.GetSingleData<RespuestaEntity>("post_estudio_socioeconomico", p);
    }
}
