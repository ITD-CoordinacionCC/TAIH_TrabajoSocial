using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-23
public sealed record RegistrarIntervencionCrisisCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarIntervencionCrisisDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarIntervencionCrisisHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarIntervencionCrisisCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarIntervencionCrisisCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.situacion = r.Datos.Situacion;
        parametros.involucrados = r.Datos.Involucrados;
        parametros.acompanamiento = r.Datos.Acompanamiento;
        parametros.acuerdos = r.Datos.Acuerdos;
        parametros.proximo_contacto = r.Datos.ProximoContacto;
        return repository.Ejecutar("dbo.post_ts_registrar_intervencion_crisis", (ExpandoObject)parametros, ct);
    }
}
