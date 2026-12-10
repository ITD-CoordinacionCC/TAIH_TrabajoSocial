using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record EstadisticasQuery(ActorTrabajoSocial Actor, FiltroConsulta Filtro, TipoReporte Tipo)
    : IRequest<IReadOnlyList<FilaReporte>>;

public sealed class EstadisticasHandler(IRepositorioLectura repository)
    : IRequestHandler<EstadisticasQuery, IReadOnlyList<FilaReporte>>
{
    public Task<IReadOnlyList<FilaReporte>> Handle(EstadisticasQuery r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.tipo = r.Tipo.ToString();
        parametros.Desde = r.Filtro.Desde;
        parametros.Hasta = r.Filtro.Hasta;
        return repository.Consultar<FilaReporte>("dbo.get_ts_estadisticas", (ExpandoObject)parametros, ct);
    }
}
