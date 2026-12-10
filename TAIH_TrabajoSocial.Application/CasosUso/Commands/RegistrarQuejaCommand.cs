using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-21
public sealed record RegistrarQuejaCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, Guid? Caso, RegistrarQuejaDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarQuejaHandler(IRepositorioEscritura repository)
    : IRequestHandler<RegistrarQuejaCommand, ResultadoEscritura>
{
    public Task<ResultadoEscritura> Handle(RegistrarQuejaCommand r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.caso = r.Caso;
        parametros.paciente = r.Datos.Paciente;
        parametros.tipo_incidente = r.Datos.TipoIncidente;
        parametros.area_involucrada = r.Datos.AreaInvolucrada;
        parametros.involucrados = r.Datos.Involucrados;
        parametros.anonima = r.Datos.Anonima;
        parametros.fecha_incidente = r.Datos.FechaIncidente;
        return repository.Ejecutar("dbo.post_ts_registrar_queja", (ExpandoObject)parametros, ct);
    }
}
