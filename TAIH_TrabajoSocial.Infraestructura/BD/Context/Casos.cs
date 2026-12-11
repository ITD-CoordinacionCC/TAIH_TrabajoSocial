using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Casos : ICasos
{
    private readonly DatabaseConfig _db;
    public Casos(DatabaseConfig db) => _db = db;

    public Task<List<CasoEntity>> GetPorPaciente(int idPaciente)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        return _db.GetData<CasoEntity>("get_casos_x_paciente", p);
    }

    // Lista todos los casos (con datos del paciente) para elegir en "Buscar caso".
    public Task<List<CasoEntity>> GetTodos(string? estado)
    {
        var p = new DynamicParameters();
        p.Add("@estado", estado);
        return _db.GetData<CasoEntity>("get_casos", p);
    }

    // CU-14 — historial del caso (timeline unificado en el SP).
    public Task<List<HistorialEventoEntity>> GetHistorial(Guid caso)
    {
        var p = new DynamicParameters();
        p.Add("@caso", caso);
        return _db.GetData<HistorialEventoEntity>("get_historial_x_caso", p);
    }

    public Task<RespuestaEntity?> Post(int idPaciente, string? episodio, string? origen, Guid? empleado)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", idPaciente);
        p.Add("@episodio", episodio);
        p.Add("@origen", origen);
        p.Add("@empleado", empleado);
        return _db.GetSingleData<RespuestaEntity>("post_caso_social", p);
    }

    public Task<RespuestaEntity?> Patch(Guid uuid, string? estado, string? motivoCierre)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        p.Add("@estado", estado);
        p.Add("@motivo_cierre", motivoCierre);
        return _db.GetSingleData<RespuestaEntity>("patch_caso_social", p);
    }
}
