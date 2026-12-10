using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-29
public sealed record RegistrarInformeSocialCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarInformeSocialDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarInformeSocialHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarInformeSocialCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarInformeSocialCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.complemento = r.Datos.Complemento;
        return repository.Ejecutar("dbo.post_ts_registrar_informe_social", (ExpandoObject)parametros, ct);
    }
}
