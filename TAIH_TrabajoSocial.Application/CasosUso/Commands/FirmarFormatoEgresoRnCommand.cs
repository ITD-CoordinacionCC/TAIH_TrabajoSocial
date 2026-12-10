using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-47
public sealed record FirmarFormatoEgresoRnCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor) : IRequest<ResultadoEscritura>;

public sealed class FirmarFormatoEgresoRnHandler(IRepositorioEscritura repository)
    : IRequestHandler<FirmarFormatoEgresoRnCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(FirmarFormatoEgresoRnCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        return repository.Ejecutar("dbo.patch_ts_firmar_formato_egreso_rn", (ExpandoObject)parametros, ct);
    }
}
