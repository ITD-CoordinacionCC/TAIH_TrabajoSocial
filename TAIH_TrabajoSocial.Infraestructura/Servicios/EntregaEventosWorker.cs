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

public sealed class EntregaEventosWorker(IServiceScopeFactory scopes, ILogger<EntregaEventosWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        using var reloj = new PeriodicTimer(TimeSpan.FromSeconds(15));
        do
        {
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                var sql = scope.ServiceProvider.GetRequiredService<RepositorioEscritura>();
                var entrega = scope.ServiceProvider.GetRequiredService<IEntregaEventos>();
                await using var db = sql.CrearConexion();
                await db.OpenAsync(ct);
                await db.ExecuteAsync(new CommandDefinition("dbo.post_ts_alertas_vencidas",
                    commandType: CommandType.StoredProcedure, cancellationToken: ct));
                var lote = await db.QueryAsync<EventoTrabajoSocial>(new CommandDefinition("dbo.patch_ts_tomar_salida",
                    commandType: CommandType.StoredProcedure, cancellationToken: ct));
                foreach (var evento in lote)
                {
                    var entregado = false;
                    try
                    {
                        using var plazo = CancellationTokenSource.CreateLinkedTokenSource(ct);
                        plazo.CancelAfter(TimeSpan.FromSeconds(20));
                        await entrega.Entregar(evento, plazo.Token);
                        entregado = true;
                    }
                    catch (Exception) when (!ct.IsCancellationRequested)
                    {
                        logger.LogWarning("Entrega pendiente para evento de Trabajo Social {Evento}", evento.Uuid);
                    }
                    await db.ExecuteAsync(new CommandDefinition("dbo.patch_ts_confirmar_salida",
                        new { evento.Uuid, evento.Arrendamiento, entregado },
                        commandType: CommandType.StoredProcedure, cancellationToken: ct));
                }
            }
            catch (Exception e) when (!ct.IsCancellationRequested)
            {
                logger.LogError("Error en la cola de Trabajo Social ({Tipo})", e.GetType().Name);
            }
        } while (await reloj.WaitForNextTickAsync(ct));
    }
}
