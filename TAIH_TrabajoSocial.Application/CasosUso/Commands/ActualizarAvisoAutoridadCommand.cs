using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-26
public sealed record ActualizarAvisoAutoridadCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarAvisoAutoridadDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarAvisoAutoridadHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarAvisoAutoridadCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarAvisoAutoridadCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.respuesta = r.Datos.Respuesta;
        return repository.Ejecutar("dbo.patch_ts_actualizar_aviso_autoridad", (ExpandoObject)parametros, ct);
    }
}
