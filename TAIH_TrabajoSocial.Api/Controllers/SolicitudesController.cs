using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class SolicitudesController : ControllerBase
{
    private readonly IMediator _mediator;
    public SolicitudesController(IMediator mediator) => _mediator = mediator;

    [HttpGet]                                            // CU-01/03
    public async Task<IActionResult> Get([FromQuery] string? estado)
        => Ok(JsonApi.Many("solicitud", await _mediator.Send(new ObtenerSolicitudesQuery(estado))));

    [HttpGet("bandeja/{empleado:guid}")]                 // CU-06
    public async Task<IActionResult> GetBandeja(Guid empleado)
        => Ok(JsonApi.Many("solicitud", await _mediator.Send(new ObtenerBandejaQuery(empleado))));

    [HttpGet("{uuid:guid}")]                             // CU-43
    public async Task<IActionResult> GetEstado(Guid uuid)
    {
        var dto = await _mediator.Send(new ObtenerEstadoSolicitudQuery(uuid));
        return dto is null ? NotFound() : Ok(JsonApi.One("solicitud", dto));
    }

    [HttpPost]                                           // CU-01
    public async Task<IActionResult> Post([FromBody] RegistrarSolicitudCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));

    [HttpPatch("asignar")]                               // CU-02
    public async Task<IActionResult> Asignar([FromBody] AsignarSolicitudCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));

    [HttpPatch]                                          // CU-03
    public async Task<IActionResult> Patch([FromBody] ActualizarSolicitudCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));
}
