using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-26
public sealed record RegistrarAvisoAutoridadCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid Caso, RegistrarAvisoAutoridadDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarAvisoAutoridadHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarAvisoAutoridadCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarAvisoAutoridadCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.tipo_caso = r.Datos.TipoCaso;
        parametros.autoridad = r.Datos.Autoridad;
        parametros.fecha_hora = r.Datos.FechaHora;
        parametros.medio = r.Datos.Medio;
        parametros.numero_oficio = r.Datos.NumeroOficio;
        parametros.quien_recibe = r.Datos.QuienRecibe;
        parametros.oficio_ref = r.Datos.OficioRef;
        return repository.Ejecutar("dbo.post_ts_registrar_aviso_autoridad", (ExpandoObject)parametros, ct);
    }
}
