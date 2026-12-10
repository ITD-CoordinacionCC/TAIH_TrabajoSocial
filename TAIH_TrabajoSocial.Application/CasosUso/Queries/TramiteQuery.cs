using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record TramiteQuery(ActorTrabajoSocial Actor, FiltroConsulta Filtro)
    : IRequest<IReadOnlyList<TramiteDto>>;

public sealed class TramiteHandler(IRepositorioLectura repository)
    : IRequestHandler<TramiteQuery, IReadOnlyList<TramiteDto>>
{
    public Task<IReadOnlyList<TramiteDto>> Handle(TramiteQuery r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.Uuid = r.Filtro.Uuid;
        parametros.Caso = r.Filtro.Caso;
        parametros.Paciente = r.Filtro.Paciente;
        parametros.CirugiaRef = r.Filtro.CirugiaRef;
        parametros.Desde = r.Filtro.Desde;
        parametros.Hasta = r.Filtro.Hasta;
        parametros.Offset = r.Filtro.Offset;
        parametros.Limite = r.Filtro.Limite;
        return repository.Consultar<TramiteDto>("dbo.get_ts_tramite", (ExpandoObject)parametros, ct);
    }
}
