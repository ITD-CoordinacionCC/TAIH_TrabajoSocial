using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CasosController : ControllerBase
{
    private readonly IMediator _mediator;
    public CasosController(IMediator mediator) => _mediator = mediator;

    // Lista todos los casos (con datos del paciente) para elegir en "Buscar caso".
    [HttpGet]
    public async Task<IActionResult> GetTodos([FromQuery] string? estado)
        => Ok(JsonApi.Many("caso", await _mediator.Send(new ObtenerTodosCasosQuery(estado))));

    [HttpGet("paciente/{idPaciente:int}")]
    public async Task<IActionResult> GetPorPaciente(int idPaciente)
        => Ok(JsonApi.Many("caso", await _mediator.Send(new ObtenerCasosQuery(idPaciente))));

    [HttpGet("{caso:guid}/historial")]                   // CU-14
    public async Task<IActionResult> GetHistorial(Guid caso)
        => Ok(JsonApi.Many("historialEvento", await _mediator.Send(new ObtenerHistorialCasoQuery(caso))));

    [HttpPost]
    public async Task<IActionResult> Post([FromBody] AbrirCasoCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));

    [HttpPatch]
    public async Task<IActionResult> Patch([FromBody] ActualizarCasoCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));
}
