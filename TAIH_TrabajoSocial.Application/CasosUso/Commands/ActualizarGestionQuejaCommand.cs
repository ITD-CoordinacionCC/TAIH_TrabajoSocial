using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-22
public sealed record ActualizarGestionQuejaCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, ActualizarGestionQuejaDto Datos) : IRequest<ResultadoEscritura>;

public sealed class ActualizarGestionQuejaHandler(IRepositorioEscritura repository)
    : IRequestHandler<ActualizarGestionQuejaCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(ActualizarGestionQuejaCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.estado = r.Datos.Estado?.ToString();
        parametros.resolucion = r.Datos.Resolucion;
        parametros.acciones = r.Datos.Acciones;
        parametros.comunicacion = r.Datos.Comunicacion;
        parametros.escalada = r.Datos.Escalada;
        return repository.Ejecutar("dbo.patch_ts_actualizar_gestion_queja", (ExpandoObject)parametros, ct);
    }
}
