using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-18
public sealed record RegistrarPlanEgresoCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarPlanEgresoDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarPlanEgresoHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarPlanEgresoCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarPlanEgresoCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.fecha_probable_alta = r.Datos.FechaProbableAlta;
        parametros.necesidades = r.Datos.Necesidades;
        parametros.acciones = r.Datos.Acciones;
        return repository.Ejecutar("dbo.post_ts_registrar_plan_egreso", (ExpandoObject)parametros, ct);
    }
}
