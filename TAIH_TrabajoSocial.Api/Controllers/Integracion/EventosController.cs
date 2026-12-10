using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// CU-37 a CU-40: avisos que nos envían otros módulos (Piso, Urgencias, Consulta Externa...).
[ApiController]
[Route("api/[controller]")]
public class EventosController : ControllerBase
{
    private readonly IMediator _mediator;
    public EventosController(IMediator mediator) => _mediator = mediator;

    // GET /api/eventos?tipo=Defuncion&procesado=false
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] string? tipo, [FromQuery] bool? procesado)
        => Ok(JsonApi.Many(TipoRecurso.Evento, await _mediator.Send(new ObtenerEventosQuery(tipo, procesado))));

    // POST /api/eventos  { idPaciente, tipo, moduloOrigen }
    [HttpPost]
    public async Task<IActionResult> Recibir([FromBody] RecibirEventoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // PATCH /api/eventos/{uuid}/atendido
    [HttpPatch("{uuid:guid}/atendido")]
    public async Task<IActionResult> MarcarAtendido(Guid uuid)
        => this.ARespuestaHttp(await _mediator.Send(new MarcarEventoAtendidoCommand(uuid)));
}
