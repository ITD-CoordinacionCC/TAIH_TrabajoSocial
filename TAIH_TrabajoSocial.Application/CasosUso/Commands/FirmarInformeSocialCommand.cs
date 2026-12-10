using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-29
public sealed record FirmarInformeSocialCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, FirmarInformeSocialDto Datos) : IRequest<ResultadoEscritura>;

public sealed class FirmarInformeSocialHandler(IRepositorioEscritura repository)
    : IRequestHandler<FirmarInformeSocialCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(FirmarInformeSocialCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.complemento = r.Datos.Complemento;
        return repository.Ejecutar("dbo.patch_ts_firmar_informe_social", (ExpandoObject)parametros, ct);
    }
}
