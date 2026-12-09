using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Pacientes : IPacientes
{
    private readonly DatabaseConfig _db;
    public Pacientes(DatabaseConfig db) => _db = db;

    public Task<List<PacienteEntity>> Get(int? idPaciente)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        return _db.GetData<PacienteEntity>("get_paciente", p);
    }
}
