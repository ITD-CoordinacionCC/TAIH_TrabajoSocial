using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-15
public sealed record RegistrarResultadoDonadorCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Gestion, RegistrarResultadoDonadorDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarResultadoDonadorHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarResultadoDonadorCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarResultadoDonadorCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.gestion = r.Gestion;
        parametros.referencia = r.Datos.Referencia;
        parametros.resultado = r.Datos.Resultado?.ToString();
        return repository.Ejecutar("dbo.post_ts_registrar_resultado_donador", (ExpandoObject)parametros, ct);
    }
}
