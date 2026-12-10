using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-19
public sealed record ActualizarApoyoEgresoCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarApoyoEgresoDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarApoyoEgresoHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarApoyoEgresoCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarApoyoEgresoCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.estado = r.Datos.Estado?.ToString();
        parametros.pendientes = r.Datos.Pendientes;
        return repository.Ejecutar("dbo.patch_ts_actualizar_apoyo_egreso", (ExpandoObject)parametros, ct);
    }
}
