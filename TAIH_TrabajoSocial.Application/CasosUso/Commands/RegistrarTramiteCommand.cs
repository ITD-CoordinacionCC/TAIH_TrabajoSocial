using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-16
public sealed record RegistrarTramiteCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarTramiteDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarTramiteHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarTramiteCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarTramiteCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.tipo = r.Datos.Tipo;
        parametros.area_responsable = r.Datos.AreaResponsable;
        parametros.fecha_compromiso = r.Datos.FechaCompromiso;
        return repository.Ejecutar("dbo.post_ts_registrar_tramite", (ExpandoObject)parametros, ct);
    }
}
