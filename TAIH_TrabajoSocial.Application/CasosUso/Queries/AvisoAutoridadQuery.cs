using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record AvisoAutoridadQuery(ActorTrabajoSocial Actor, FiltroConsulta Filtro)
    : IRequest<IReadOnlyList<AvisoAutoridadDto>>;

public sealed class AvisoAutoridadHandler(IRepositorioLectura repository)
    : IRequestHandler<AvisoAutoridadQuery, IReadOnlyList<AvisoAutoridadDto>>
{
    public Task<IReadOnlyList<AvisoAutoridadDto>> Handle(AvisoAutoridadQuery r, CancellationToken ct)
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
        return repository.Consultar<AvisoAutoridadDto>("dbo.get_ts_aviso_autoridad", (ExpandoObject)parametros, ct);
    }
}
