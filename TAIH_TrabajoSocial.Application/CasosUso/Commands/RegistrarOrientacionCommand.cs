using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-13
public sealed record RegistrarOrientacionCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarOrientacionDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarOrientacionHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarOrientacionCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarOrientacionCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.dirigido_a = r.Datos.DirigidoA;
        parametros.tema = r.Datos.Tema;
        parametros.contenido = r.Datos.Contenido;
        parametros.material_entregado = r.Datos.MaterialEntregado;
        return repository.Ejecutar("dbo.post_ts_registrar_orientacion", (ExpandoObject)parametros, ct);
    }
}
