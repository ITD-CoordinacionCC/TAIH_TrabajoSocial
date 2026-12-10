using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

// CU-47
public sealed record RegistrarFormatoEgresoRnCommand(Guid Operacion, Guid Uuid, ActorTrabajoSocial Actor, RegistrarFormatoEgresoRnDto Datos) : IRequest<ResultadoEscritura>;

public sealed class RegistrarFormatoEgresoRnHandler(IRepositorioEscritura repository, IVerificacionesClinicas? verificaciones = null)
    : IRequestHandler<RegistrarFormatoEgresoRnCommand, ResultadoEscritura>
{
    public async Task<ResultadoEscritura> Handle(RegistrarFormatoEgresoRnCommand r, CancellationToken ct)
    {
        if (verificaciones is null)
            return new("503", "La integración de verificaciones clínicas no está configurada", r.Uuid);
        if (!await verificaciones.VerificarBinomioYReceptor(r.Datos.PacienteMadre!.Value, r.Datos.PacienteBebe!.Value, r.Datos.QuienRecibe!, ct))
            return new("409", "No se pudo verificar el requisito con el módulo responsable", r.Uuid);
        dynamic parametros = new ExpandoObject();
        parametros.operacion = r.Operacion;
        parametros.uuid = r.Uuid;
        parametros.actor = r.Actor.Empleado;
        parametros.coordinador = r.Actor.Coordinador;
        parametros.paciente_madre = r.Datos.PacienteMadre;
        parametros.paciente_bebe = r.Datos.PacienteBebe;
        parametros.solicitado_por = r.Datos.SolicitadoPor;
        parametros.quien_recibe = r.Datos.QuienRecibe;
        return await repository.Ejecutar("dbo.post_ts_registrar_formato_egreso_rn", (ExpandoObject)parametros, ct);
    }
}
