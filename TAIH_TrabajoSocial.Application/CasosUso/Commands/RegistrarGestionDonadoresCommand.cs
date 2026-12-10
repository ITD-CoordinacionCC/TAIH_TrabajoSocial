using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-15
public sealed record RegistrarGestionDonadoresCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarGestionDonadoresDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarGestionDonadoresHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarGestionDonadoresCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarGestionDonadoresCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.cirugia_ref = r.Datos.CirugiaRef;
        parametros.donadores_requeridos = r.Datos.DonadoresRequeridos;
        parametros.fecha_limite = r.Datos.FechaLimite;
        return repository.Ejecutar("dbo.post_ts_registrar_gestion_donadores", (ExpandoObject)parametros, ct);
    }
}
