using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-47
public sealed record AutorizarFormatoEgresoRnCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor) : IRequest<ResultadoEscritura>;

public sealed class AutorizarFormatoEgresoRnHandler(IRepositorioEscritura repository)
    : IRequestHandler<AutorizarFormatoEgresoRnCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(AutorizarFormatoEgresoRnCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        return repository.Ejecutar("dbo.patch_ts_autorizar_formato_egreso_rn", (ExpandoObject)parametros, ct);
    }
}
