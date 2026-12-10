using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Recursos Humanos: turnos y guardias, asistencia e incidencias.
[ApiController]
[Route("api/[controller]")]
public class JornadaController : ControllerBase
{
    private readonly IMediator _mediator;
    public JornadaController(IMediator mediator) => _mediator = mediator;

    // RH-05
    [HttpGet("turnos")]
    public async Task<IActionResult> GetTurnos()
        => Ok(JsonApi.Many(TipoRecurso.Turno, await _mediator.Send(new ObtenerTurnosQuery())));

    // GET /api/jornada/rol-turnos?fechaInicio=2026-12-01&fechaFin=2026-12-31&area=
    [HttpGet("rol-turnos")]
    public async Task<IActionResult> GetRolTurnos([FromQuery] ObtenerRolTurnosQuery query)
        => Ok(JsonApi.Many(TipoRecurso.AsignacionTurno, await _mediator.Send(query)));

    [HttpPost("rol-turnos")]
    public async Task<IActionResult> AsignarTurno([FromBody] AsignarTurnoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // RH-04
    [HttpGet("asistencia")]
    public async Task<IActionResult> GetAsistencia([FromQuery] ObtenerAsistenciaQuery query)
        => Ok(JsonApi.Many(TipoRecurso.Asistencia, await _mediator.Send(query)));

    [HttpPost("asistencia")]
    public async Task<IActionResult> RegistrarAsistencia([FromBody] RegistrarAsistenciaCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // RH-06
    [HttpGet("incidencias")]
    public async Task<IActionResult> GetIncidencias([FromQuery] Guid? empleado, [FromQuery] string? estado)
        => Ok(JsonApi.Many(TipoRecurso.Incidencia, await _mediator.Send(new ObtenerIncidenciasQuery(empleado, estado))));

    [HttpPost("incidencias")]
    public async Task<IActionResult> RegistrarIncidencia([FromBody] RegistrarIncidenciaCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpPatch("incidencias")]
    public async Task<IActionResult> ResolverIncidencia([FromBody] ResolverIncidenciaCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));
}
