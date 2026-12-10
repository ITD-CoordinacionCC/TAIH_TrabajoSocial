using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-27
public sealed record RegistrarAtencionDefuncionCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarAtencionDefuncionDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarAtencionDefuncionHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarAtencionDefuncionCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarAtencionDefuncionCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.situacion = r.Datos.Situacion;
        parametros.acompanamiento = r.Datos.Acompanamiento;
        parametros.acuerdos = r.Datos.Acuerdos;
        return repository.Ejecutar("dbo.post_ts_registrar_atencion_defuncion", (ExpandoObject)parametros, ct);
    }
}
