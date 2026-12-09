using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class SolicitudesController : ControllerBase
{
    private readonly IMediator _mediator;
    public SolicitudesController(IMediator mediator) => _mediator = mediator;

    // GET /api/solicitudes?estado=Recibida
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] string? estado)
        => Ok(await _mediator.Send(new ObtenerSolicitudesQuery(estado)));

    // POST /api/solicitudes
    [HttpPost]
    public async Task<IActionResult> Post([FromBody] RegistrarSolicitudCommand command)
        => Ok(await _mediator.Send(command));

    // PATCH /api/solicitudes
    [HttpPatch]
    public async Task<IActionResult> Patch([FromBody] ActualizarSolicitudCommand command)
        => Ok(await _mediator.Send(command));
}
