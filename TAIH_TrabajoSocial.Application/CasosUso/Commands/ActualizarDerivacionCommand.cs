using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-17
public sealed record ActualizarDerivacionCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarDerivacionDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarDerivacionHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarDerivacionCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarDerivacionCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.estado = r.Datos.Estado?.ToString();
        parametros.respuesta = r.Datos.Respuesta;
        return repository.Ejecutar("dbo.patch_ts_actualizar_derivacion", (ExpandoObject)parametros, ct);
    }
}
