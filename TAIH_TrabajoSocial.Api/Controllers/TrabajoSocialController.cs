using System;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application.TrabajoSocial;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Api.TrabajoSocial;

[ApiController]
[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
[Authorize(Policy = "TrabajoSocial")]
[Route("api/trabajo-social")]
public sealed partial class TrabajoSocialController : ControllerBase
{
    private readonly IMediator mediator;

    public TrabajoSocialController(IMediator mediator) => this.mediator = mediator;

    private ActorTrabajoSocial? Actor => Guid.TryParse(User.FindFirst("empleado_uuid")?.Value, out var uuid)
        && uuid != Guid.Empty ? new(uuid, User.IsInRole("CoordinadorTrabajoSocial")) : null;

    private async Task<IActionResult> Escribir(Guid? operacion,
        Func<ActorTrabajoSocial, Guid, IRequest<ResultadoEscritura>> solicitud, CancellationToken ct)
    {
        if (Actor is not { } actor) return Forbid();
        if (operacion is null || operacion == Guid.Empty)
            return BadRequest(new { mensaje = "Idempotency-Key debe ser un UUID no vacío" });
        var resultado = await mediator.Send(solicitud(actor, operacion.Value), ct);
        return StatusCode(int.Parse(resultado.Codigo, System.Globalization.CultureInfo.InvariantCulture), resultado);
    }

    private async Task<IActionResult> Leer<T>(FiltroConsulta filtro,
        Func<ActorTrabajoSocial, IRequest<T>> solicitud, CancellationToken ct)
    {
        if (Actor is not { } actor) return Forbid();
        if (filtro.Desde >= filtro.Hasta || filtro.Caso == Guid.Empty || filtro.Uuid == Guid.Empty)
            return BadRequest(new { mensaje = "Filtros inválidos. Hasta es exclusivo" });
        return Ok(await mediator.Send(solicitud(actor), ct));
    }

    // CU-13
    [HttpPost("orientaciones")]
    public Task<IActionResult> RegistrarOrientacion([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarOrientacionDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarOrientacionCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-15
    [HttpPost("donadores")]
    public Task<IActionResult> RegistrarGestionDonadores([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarGestionDonadoresDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarGestionDonadoresCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-15
    [HttpPatch("donadores/{uuid:guid}")]
    public Task<IActionResult> ActualizarGestionDonadores([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarGestionDonadoresDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarGestionDonadoresCommand(clave, uuid, actor, datos), ct);

    // CU-15
    [HttpPost("donadores/{gestion:guid}/resultados")]
    public Task<IActionResult> RegistrarResultadoDonador([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid gestion, RegistrarResultadoDonadorDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new RegistrarResultadoDonadorCommand(clave, clave, actor, gestion, datos), ct);

    // CU-16
    [HttpPost("tramites")]
    public Task<IActionResult> RegistrarTramite([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarTramiteDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarTramiteCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-16
    [HttpPatch("tramites/{uuid:guid}")]
    public Task<IActionResult> ActualizarTramite([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarTramiteDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarTramiteCommand(clave, uuid, actor, datos), ct);

    // CU-17
    [HttpPost("derivaciones")]
    public Task<IActionResult> RegistrarDerivacion([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarDerivacionDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarDerivacionCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-17
    [HttpPatch("derivaciones/{uuid:guid}")]
    public Task<IActionResult> ActualizarDerivacion([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarDerivacionDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarDerivacionCommand(clave, uuid, actor, datos), ct);

    // CU-18
    [HttpPost("planes-egreso")]
    public Task<IActionResult> RegistrarPlanEgreso([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarPlanEgresoDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarPlanEgresoCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-19
    [HttpPatch("planes-egreso/{uuid:guid}/apoyo")]
    public Task<IActionResult> ActualizarApoyoEgreso([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarApoyoEgresoDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarApoyoEgresoCommand(clave, uuid, actor, datos), ct);

    // CU-20
    [HttpPost("seguimientos")]
    public Task<IActionResult> RegistrarSeguimiento([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarSeguimientoDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarSeguimientoCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-21
    [HttpPost("quejas")]
    public Task<IActionResult> RegistrarQueja([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarQuejaDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new RegistrarQuejaCommand(clave, clave, actor, caso, datos), ct);

    // CU-22
    [HttpPatch("quejas/{uuid:guid}/gestion")]
    public Task<IActionResult> ActualizarGestionQueja([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarGestionQuejaDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarGestionQuejaCommand(clave, uuid, actor, datos), ct);

    // CU-23
    [HttpPost("crisis")]
    public Task<IActionResult> RegistrarIntervencionCrisis([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarIntervencionCrisisDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarIntervencionCrisisCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-24
    [HttpPost("contactos-familiares")]
    public Task<IActionResult> RegistrarContactoFamiliar([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarContactoFamiliarDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarContactoFamiliarCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-25
    [HttpPost("identificaciones")]
    public Task<IActionResult> RegistrarIdentificacion([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarIdentificacionDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarIdentificacionCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-26
    [HttpPost("avisos-autoridad")]
    public Task<IActionResult> RegistrarAvisoAutoridad([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarAvisoAutoridadDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarAvisoAutoridadCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-26
    [HttpPatch("avisos-autoridad/{uuid:guid}")]
    public Task<IActionResult> ActualizarAvisoAutoridad([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarAvisoAutoridadDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarAvisoAutoridadCommand(clave, uuid, actor, datos), ct);

    // CU-27
    [HttpPost("defunciones")]
    public Task<IActionResult> RegistrarAtencionDefuncion([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarAtencionDefuncionDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarAtencionDefuncionCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-28
    [HttpPatch("planes-egreso/{uuid:guid}/sin-red")]
    public Task<IActionResult> ActualizarEgresoSinRed([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, ActualizarEgresoSinRedDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new ActualizarEgresoSinRedCommand(clave, uuid, actor, datos), ct);

    // CU-29
    [HttpPost("informes")]
    public Task<IActionResult> RegistrarInformeSocial([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarInformeSocialDto datos, CancellationToken ct)
        => caso is null || caso == Guid.Empty
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Se requiere el UUID del caso" }))
            : Escribir(operacion, (actor, clave) => new RegistrarInformeSocialCommand(clave, clave, actor, caso!.Value, datos), ct);

    // CU-34
    [HttpPost("notas-sociales")]
    public Task<IActionResult> RegistrarNotaSocial([FromHeader(Name = "Idempotency-Key")] Guid? operacion, [FromQuery] Guid? caso, RegistrarNotaSocialDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new RegistrarNotaSocialCommand(clave, clave, actor, caso, datos), ct);

    // CU-42
    [HttpPost("validaciones-prequirurgicas")]
    public Task<IActionResult> RegistrarValidacionPrequirurgica([FromHeader(Name = "Idempotency-Key")] Guid? operacion, RegistrarValidacionPrequirurgicaDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new RegistrarValidacionPrequirurgicaCommand(clave, clave, actor, datos), ct);

    // CU-47
    [HttpPost("formatos-egreso-rn")]
    public Task<IActionResult> RegistrarFormatoEgresoRn([FromHeader(Name = "Idempotency-Key")] Guid? operacion, RegistrarFormatoEgresoRnDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new RegistrarFormatoEgresoRnCommand(clave, clave, actor, datos), ct);

    // CU-29
    [HttpPatch("informes/{uuid:guid}/firma")]
    public Task<IActionResult> FirmarInformeSocial([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, FirmarInformeSocialDto datos, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new FirmarInformeSocialCommand(clave, uuid, actor, datos), ct);

    // CU-47
    [HttpPatch("formatos-egreso-rn/{uuid:guid}/firma")]
    public Task<IActionResult> FirmarFormatoEgresoRn([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new FirmarFormatoEgresoRnCommand(clave, uuid, actor), ct);

    // CU-47
    [HttpPatch("formatos-egreso-rn/{uuid:guid}/autorizacion")]
    [Authorize(Roles = "CoordinadorTrabajoSocial")]
    public Task<IActionResult> AutorizarFormatoEgresoRn([FromHeader(Name = "Idempotency-Key")] Guid? operacion, Guid uuid, CancellationToken ct)
        => Escribir(operacion, (actor, clave) => new AutorizarFormatoEgresoRnCommand(clave, uuid, actor), ct);

    [HttpGet("orientaciones")]
    public Task<IActionResult> Orientacion([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new OrientacionQuery(actor, filtro), ct);

    [HttpGet("donadores")]
    public Task<IActionResult> GestionDonadores([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new GestionDonadoresQuery(actor, filtro), ct);

    [HttpGet("donadores/{gestion:guid}/resultados")]
    public Task<IActionResult> ResultadoDonador([FromQuery] FiltroConsulta filtro, Guid gestion, CancellationToken ct)
        => Leer(filtro, actor => new ResultadoDonadorQuery(actor, filtro, gestion), ct);

    [HttpGet("tramites")]
    public Task<IActionResult> Tramite([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new TramiteQuery(actor, filtro), ct);

    [HttpGet("derivaciones")]
    public Task<IActionResult> Derivacion([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new DerivacionQuery(actor, filtro), ct);

    [HttpGet("planes-egreso")]
    public Task<IActionResult> PlanEgreso([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new PlanEgresoQuery(actor, filtro), ct);

    [HttpGet("seguimientos")]
    public Task<IActionResult> Seguimiento([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new SeguimientoQuery(actor, filtro), ct);

    [HttpGet("quejas")]
    public Task<IActionResult> Queja([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new QuejaQuery(actor, filtro), ct);

    [HttpGet("crisis")]
    public Task<IActionResult> IntervencionCrisis([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new IntervencionCrisisQuery(actor, filtro), ct);

    [HttpGet("contactos-familiares")]
    public Task<IActionResult> ContactoFamiliar([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new ContactoFamiliarQuery(actor, filtro), ct);

    [HttpGet("identificaciones")]
    public Task<IActionResult> Identificacion([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new IdentificacionQuery(actor, filtro), ct);

    [HttpGet("avisos-autoridad")]
    public Task<IActionResult> AvisoAutoridad([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new AvisoAutoridadQuery(actor, filtro), ct);

    [HttpGet("defunciones")]
    public Task<IActionResult> AtencionDefuncion([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new AtencionDefuncionQuery(actor, filtro), ct);

    [HttpGet("informes")]
    public Task<IActionResult> InformeSocial([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new InformeSocialQuery(actor, filtro), ct);

    [HttpGet("notas-sociales")]
    public Task<IActionResult> NotaSocial([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new NotaSocialQuery(actor, filtro), ct);

    [HttpGet("validaciones-prequirurgicas")]
    public Task<IActionResult> ValidacionPrequirurgica([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new ValidacionPrequirurgicaQuery(actor, filtro), ct);

    [HttpGet("formatos-egreso-rn")]
    public Task<IActionResult> FormatoEgresoRn([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new FormatoEgresoRnQuery(actor, filtro), ct);

    [HttpGet("estudios")]
    public Task<IActionResult> Estudios([FromQuery] FiltroConsulta filtro, CancellationToken ct)
        => Leer(filtro, actor => new EstudiosQuery(actor, filtro), ct);

    [HttpGet("estadisticas")]
    [Authorize(Roles = "CoordinadorTrabajoSocial")]
    public Task<IActionResult> Estadisticas([FromQuery] FiltroConsulta filtro, [FromQuery] TipoReporte? tipo, CancellationToken ct)
        => tipo is null || filtro.Desde is null || filtro.Hasta is null || !Enum.IsDefined(tipo.Value)
            ? Task.FromResult<IActionResult>(BadRequest(new { mensaje = "Indica el reporte y el periodo" }))
            : Leer(filtro, actor => new EstadisticasQuery(actor, filtro, tipo!.Value), ct);
}
