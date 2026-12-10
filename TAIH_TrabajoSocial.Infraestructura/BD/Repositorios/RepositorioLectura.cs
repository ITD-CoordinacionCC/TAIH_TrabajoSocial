using System;
using System.Collections.Generic;
using System.Data;
using System.Threading;
using System.Threading.Tasks;
using Dapper;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using TAIH_TrabajoSocial.Application.TrabajoSocial;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Infraestructura.TrabajoSocial;

public sealed class RepositorioLectura(IConfiguration config) : IRepositorioLectura
{
    public async Task<IReadOnlyList<T>> Consultar<T>(string procedimiento, object parametros, CancellationToken ct)
    {
        await using var db = new SqlConnection(config.GetConnectionString("Replica")
            ?? throw new InvalidOperationException("Falta ConnectionStrings:Replica"));
        var filas = await db.QueryAsync<T>(new CommandDefinition(procedimiento,
            new DynamicParameters(parametros), commandType: CommandType.StoredProcedure, cancellationToken: ct));
        return filas.AsList();
    }
}
