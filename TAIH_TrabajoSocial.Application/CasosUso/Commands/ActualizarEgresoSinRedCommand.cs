using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-28
public sealed record ActualizarEgresoSinRedCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarEgresoSinRedDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarEgresoSinRedHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarEgresoSinRedCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarEgresoSinRedCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.estado = r.Datos.Estado?.ToString();
        parametros.pendientes = r.Datos.Pendientes;
        parametros.alternativa_interna = r.Datos.AlternativaInterna;
        parametros.traslado = r.Datos.Traslado;
        parametros.fecha_egreso = r.Datos.FechaEgreso;
        return repository.Ejecutar("dbo.patch_ts_actualizar_egreso_sin_red", (ExpandoObject)parametros, ct);
    }
}
