using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Recursos Humanos: áreas (organigrama), puestos, plazas, roles y roles por módulo.
[ApiController]
[Route("api/[controller]")]
public class OrganizacionController : ControllerBase
{
    private readonly IMediator _mediator;
    public OrganizacionController(IMediator mediator) => _mediator = mediator;

    // RH-03
    [HttpGet("areas")]
    public async Task<IActionResult> GetAreas([FromQuery] bool? activa)
        => Ok(await _mediator.Send(new ObtenerAreasQuery(activa)));

    [HttpPost("areas")]
    public async Task<IActionResult> RegistrarArea([FromBody] RegistrarAreaCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpPatch("areas")]
    public async Task<IActionResult> ActualizarArea([FromBody] ActualizarAreaCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // RH-02
    [HttpGet("puestos")]
    public async Task<IActionResult> GetPuestos([FromQuery] bool? activo)
        => Ok(await _mediator.Send(new ObtenerPuestosQuery(activo)));

    [HttpPost("puestos")]
    public async Task<IActionResult> RegistrarPuesto([FromBody] RegistrarPuestoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpPatch("puestos")]
    public async Task<IActionResult> ActualizarPuesto([FromBody] ActualizarPuestoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpGet("plazas")]
    public async Task<IActionResult> GetPlazas([FromQuery] Guid? puesto, [FromQuery] Guid? area)
        => Ok(await _mediator.Send(new ObtenerPlazasQuery(puesto, area)));

    [HttpPost("plazas")]
    public async Task<IActionResult> RegistrarPlazas([FromBody] RegistrarPlazasCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // Roles y roles por módulo
    [HttpGet("roles")]
    public async Task<IActionResult> GetRoles()
        => Ok(await _mediator.Send(new ObtenerRolesQuery()));

    [HttpPost("roles")]
    public async Task<IActionResult> RegistrarRol([FromBody] RegistrarRolCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpGet("roles-modulo")]
    public async Task<IActionResult> GetRolesModulo([FromQuery] Guid? area)
        => Ok(await _mediator.Send(new ObtenerRolesModuloQuery(area)));

    [HttpPost("roles-modulo")]
    public async Task<IActionResult> AsignarRolModulo([FromBody] AsignarRolModuloCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));
}
