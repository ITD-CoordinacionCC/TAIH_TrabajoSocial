using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-25
public sealed record RegistrarIdentificacionCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarIdentificacionDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarIdentificacionHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarIdentificacionCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarIdentificacionCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.situacion = r.Datos.Situacion;
        parametros.acuerdos = r.Datos.Acuerdos;
        parametros.identidad_confirmada_ref = r.Datos.IdentidadConfirmadaRef;
        return repository.Ejecutar("dbo.post_ts_registrar_identificacion", (ExpandoObject)parametros, ct);
    }
}
