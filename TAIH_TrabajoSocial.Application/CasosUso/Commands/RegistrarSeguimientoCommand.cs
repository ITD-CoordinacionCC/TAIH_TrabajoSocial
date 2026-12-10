using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-20
public sealed record RegistrarSeguimientoCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarSeguimientoDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarSeguimientoHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarSeguimientoCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarSeguimientoCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.tipo = r.Datos.Tipo?.ToString();
        parametros.medio = r.Datos.Medio;
        parametros.resultado = r.Datos.Resultado;
        parametros.pendientes = r.Datos.Pendientes;
        parametros.proximo_contacto = r.Datos.ProximoContacto;
        parametros.revision_citas = r.Datos.RevisionCitas;
        return repository.Ejecutar("dbo.post_ts_registrar_seguimiento", (ExpandoObject)parametros, ct);
    }
}
