using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record ResultadoDonadorQuery(ActorTrabajoSocial Actor, FiltroConsulta Filtro, Guid Gestion)
    : IRequest<IReadOnlyList<ResultadoDonadorDto>>;

public sealed class ResultadoDonadorHandler(IRepositorioLectura repository)
    : IRequestHandler<ResultadoDonadorQuery, IReadOnlyList<ResultadoDonadorDto>>
{
    public Task<IReadOnlyList<ResultadoDonadorDto>> Handle(ResultadoDonadorQuery r, CancellationToken ct)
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
        parametros.gestion = r.Gestion;
        return repository.Consultar<ResultadoDonadorDto>("dbo.get_ts_resultado_donador", (ExpandoObject)parametros, ct);
    }
}
