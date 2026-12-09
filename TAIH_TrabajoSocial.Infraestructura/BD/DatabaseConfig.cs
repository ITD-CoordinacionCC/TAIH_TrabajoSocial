using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;

namespace TAIH_TrabajoSocial.Infraestructura;

// Igual que en Préstamos: recibe la cadena de conexión y ejecuta stored procedures con Dapper.
public class DatabaseConfig
{
    private readonly string? _conexion;

    static DatabaseConfig()
    {
        // Mapea columnas snake_case (id_paciente) a propiedades PascalCase (IdPaciente).
        DefaultTypeMap.MatchNamesWithUnderscores = true;
    }

    public DatabaseConfig(string? conexion) => _conexion = conexion;

    private SqlConnection Conexion() => new SqlConnection(_conexion);

    public async Task<List<T>> GetData<T>(string storedProcedure, DynamicParameters? parameters = null)
    {
        using var conect = Conexion();
        var data = await conect.QueryAsync<T>(storedProcedure, parameters, commandType: CommandType.StoredProcedure);
        return data.ToList();
    }

    public async Task<T?> GetSingleData<T>(string storedProcedure, DynamicParameters? parameters = null)
    {
        using var conect = Conexion();
        return await conect.QueryFirstOrDefaultAsync<T>(storedProcedure, parameters, commandType: CommandType.StoredProcedure);
    }
}
