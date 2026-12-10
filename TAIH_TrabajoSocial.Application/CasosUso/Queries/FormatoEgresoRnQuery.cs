using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record FormatoEgresoRnQuery(ActorTrabajoSocial Actor, FiltroConsulta Filtro)
    : IRequest<IReadOnlyList<FormatoEgresoRnDto>>;

public sealed class FormatoEgresoRnHandler(IRepositorioLectura repository)
    : IRequestHandler<FormatoEgresoRnQuery, IReadOnlyList<FormatoEgresoRnDto>>
{
    public Task<IReadOnlyList<FormatoEgresoRnDto>> Handle(FormatoEgresoRnQuery r, CancellationToken ct)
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
        return repository.Consultar<FormatoEgresoRnDto>("dbo.get_ts_formato_egreso_rn", (ExpandoObject)parametros, ct);
    }
}
