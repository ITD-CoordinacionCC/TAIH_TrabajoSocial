using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-15
public sealed record ActualizarGestionDonadoresCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarGestionDonadoresDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarGestionDonadoresHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarGestionDonadoresCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarGestionDonadoresCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.fecha_limite = r.Datos.FechaLimite;
        return repository.Ejecutar("dbo.patch_ts_actualizar_gestion_donadores", (ExpandoObject)parametros, ct);
    }
}
