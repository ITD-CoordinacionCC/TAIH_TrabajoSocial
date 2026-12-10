using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-24
public sealed record RegistrarContactoFamiliarCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarContactoFamiliarDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarContactoFamiliarHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarContactoFamiliarCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarContactoFamiliarCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.medio = r.Datos.Medio;
        parametros.fecha_accion = r.Datos.FechaAccion;
        parametros.resultado_contacto = r.Datos.ResultadoContacto;
        parametros.familiar_responsable = r.Datos.FamiliarResponsable;
        parametros.datos_contacto = r.Datos.DatosContacto;
        return repository.Ejecutar("dbo.post_ts_registrar_contacto_familiar", (ExpandoObject)parametros, ct);
    }
}
