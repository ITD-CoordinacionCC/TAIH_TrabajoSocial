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

    // GET /api/solicitudes?estado=Recibida           (CU-01/03)
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] string? estado)
        => Ok(await _mediator.Send(new ObtenerSolicitudesQuery(estado)));

    // GET /api/solicitudes/bandeja/{empleado}         (CU-06)
    [HttpGet("bandeja/{empleado:guid}")]
    public async Task<IActionResult> GetBandeja(Guid empleado)
        => Ok(await _mediator.Send(new ObtenerBandejaQuery(empleado)));

    // GET /api/solicitudes/{uuid}                     (CU-43: estado de una solicitud)
    [HttpGet("{uuid:guid}")]
    public async Task<IActionResult> GetEstado(Guid uuid)
        => Ok(await _mediator.Send(new ObtenerEstadoSolicitudQuery(uuid)));

    // POST /api/solicitudes                           (CU-01)
    [HttpPost]
    public async Task<IActionResult> Post([FromBody] RegistrarSolicitudCommand command)
        => Ok(await _mediator.Send(command));

    // PATCH /api/solicitudes/asignar                  (CU-02)
    [HttpPatch("asignar")]
    public async Task<IActionResult> Asignar([FromBody] AsignarSolicitudCommand command)
        => Ok(await _mediator.Send(command));

    // PATCH /api/solicitudes                          (CU-03)
    [HttpPatch]
    public async Task<IActionResult> Patch([FromBody] ActualizarSolicitudCommand command)
        => Ok(await _mediator.Send(command));
}
