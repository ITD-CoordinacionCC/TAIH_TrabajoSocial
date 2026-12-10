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

public sealed class RepositorioEscritura(IConfiguration config) : IRepositorioEscritura
{
    internal SqlConnection CrearConexion() => new(config.GetConnectionString("Primary")
        ?? throw new InvalidOperationException("Falta ConnectionStrings:Primary"));

    public async Task<ResultadoEscritura> Ejecutar(string procedimiento, object parametros, CancellationToken ct)
    {
        await using var db = CrearConexion();
        return await db.QuerySingleAsync<ResultadoEscritura>(new CommandDefinition(procedimiento,
            new DynamicParameters(parametros), commandType: CommandType.StoredProcedure, cancellationToken: ct));
    }
}
