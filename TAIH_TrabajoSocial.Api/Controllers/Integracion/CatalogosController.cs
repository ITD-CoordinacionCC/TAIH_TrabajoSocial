using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// CU-46: catálogos operativos de Trabajo Social.
[ApiController]
[Route("api/[controller]")]
public class CatalogosController : ControllerBase
{
    private readonly IMediator _mediator;
    public CatalogosController(IMediator mediator) => _mediator = mediator;

    [HttpGet("prioridades")]
    public async Task<IActionResult> GetPrioridades()
        => Ok(JsonApi.Many(TipoRecurso.Prioridad, await _mediator.Send(new ObtenerPrioridadesQuery())));

    [HttpPost("prioridades")]
    public async Task<IActionResult> RegistrarPrioridad([FromBody] RegistrarPrioridadCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpPatch("prioridades")]
    public async Task<IActionResult> ActualizarPrioridad([FromBody] ActualizarPrioridadCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpGet("niveles")]
    public async Task<IActionResult> GetNiveles()
        => Ok(JsonApi.Many(TipoRecurso.NivelSocioeconomico, await _mediator.Send(new ObtenerNivelesQuery())));

    [HttpPost("niveles")]
    public async Task<IActionResult> RegistrarNivel([FromBody] RegistrarNivelCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    [HttpPatch("niveles")]
    public async Task<IActionResult> ActualizarNivel([FromBody] ActualizarNivelCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));
}
