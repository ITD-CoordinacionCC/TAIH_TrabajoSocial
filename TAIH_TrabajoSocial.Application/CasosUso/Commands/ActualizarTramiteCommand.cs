using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-16
public sealed record ActualizarTramiteCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarTramiteDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarTramiteHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarTramiteCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarTramiteCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.estado = r.Datos.Estado?.ToString();
        parametros.avance = r.Datos.Avance;
        return repository.Ejecutar("dbo.patch_ts_actualizar_tramite", (ExpandoObject)parametros, ct);
    }
}
