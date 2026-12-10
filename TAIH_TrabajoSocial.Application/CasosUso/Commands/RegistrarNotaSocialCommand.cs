using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-34
public sealed record RegistrarNotaSocialCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid? Caso, RegistrarNotaSocialDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarNotaSocialHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarNotaSocialCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarNotaSocialCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.paciente = r.Datos.Paciente;
        parametros.tipo = r.Datos.Tipo?.ToString();
        parametros.contenido = r.Datos.Contenido;
        return repository.Ejecutar("dbo.post_ts_registrar_nota_social", (ExpandoObject)parametros, ct);
    }
}
