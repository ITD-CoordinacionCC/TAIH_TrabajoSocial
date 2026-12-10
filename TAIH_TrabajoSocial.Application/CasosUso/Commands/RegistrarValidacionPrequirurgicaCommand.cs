using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-42
public sealed record RegistrarValidacionPrequirurgicaCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, RegistrarValidacionPrequirurgicaDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarValidacionPrequirurgicaHandler(IRepositorioEscritura repository, IVerificacionesClinicas? verificaciones = null)
    : IRequestHandler<RegistrarValidacionPrequirurgicaCommand, ResultadoEscritura>
{
    public async Task<ResultadoEscritura> Handle(RegistrarValidacionPrequirurgicaCommand r, CancellationToken ct)
    {
        if (verificaciones is null)
            return new("503", "La integración de verificaciones clínicas no está configurada", r.Uuid);
        var cirugia = await verificaciones.ConsultarCirugia(r.Datos.Paciente!.Value, r.Datos.CirugiaRef!, ct);
        if (cirugia is null || cirugia.DonadoresRequeridos < 0)
            return new("409", "No se pudo verificar el requisito con el módulo responsable", r.Uuid);
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.paciente = r.Datos.Paciente;
        parametros.cirugia_ref = r.Datos.CirugiaRef;
        parametros.urgente = cirugia.Urgente;
        parametros.donadores_exigidos = cirugia.DonadoresRequeridos;
        parametros.clasificacion_vigente = r.Datos.ClasificacionVigente;
        parametros.insumos_gestionados = r.Datos.InsumosGestionados;
        parametros.familiar_responsable = r.Datos.FamiliarResponsable;
        parametros.motivos = r.Datos.Motivos;
        return await repository.Ejecutar("dbo.post_ts_registrar_validacion_prequirurgica", (ExpandoObject)parametros, ct);
    }
}
