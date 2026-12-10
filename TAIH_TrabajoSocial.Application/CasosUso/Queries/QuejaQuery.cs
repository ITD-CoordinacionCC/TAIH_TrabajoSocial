using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record QuejaQuery(ActorTrabajoSocial Actor, FiltroConsulta Filtro)
    : IRequest<IReadOnlyList<QuejaDto>>;

public sealed class QuejaHandler(IRepositorioLectura repository)
    : IRequestHandler<QuejaQuery, IReadOnlyList<QuejaDto>>
{
    public Task<IReadOnlyList<QuejaDto>> Handle(QuejaQuery r, CancellationToken ct)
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
        return repository.Consultar<QuejaDto>("dbo.get_ts_queja", (ExpandoObject)parametros, ct);
    }
}
