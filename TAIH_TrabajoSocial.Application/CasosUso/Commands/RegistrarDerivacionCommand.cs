using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-17
public sealed record RegistrarDerivacionCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarDerivacionDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarDerivacionHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarDerivacionCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarDerivacionCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.modulo_destino = r.Datos.ModuloDestino;
        parametros.motivo = r.Datos.Motivo;
        parametros.prioridad = r.Datos.Prioridad?.ToString();
        parametros.destino_integrado = r.Datos.DestinoIntegrado;
        return repository.Ejecutar("dbo.post_ts_registrar_derivacion", (ExpandoObject)parametros, ct);
    }
}
