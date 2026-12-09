using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Egreso : IEgreso
{
    private readonly DatabaseConfig _db;
    public Egreso(DatabaseConfig db) => _db = db;

    // CU-44 — estado del egreso social del paciente.
    public Task<EgresoEstadoEntity?> GetEstadoPorPaciente(int idPaciente)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        return _db.GetSingleData<EgresoEstadoEntity>("get_estado_egreso_x_paciente", p);
    }
}
