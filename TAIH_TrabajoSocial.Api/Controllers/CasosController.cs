using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CasosController : ControllerBase
{
    private readonly IMediator _mediator;
    public CasosController(IMediator mediator) => _mediator = mediator;

    // GET /api/casos/paciente/1001
    [HttpGet("paciente/{idPaciente:int}")]
    public async Task<IActionResult> GetPorPaciente(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerCasosQuery(idPaciente)));

    // GET /api/casos/{caso}/historial          (CU-14)
    [HttpGet("{caso:guid}/historial")]
    public async Task<IActionResult> GetHistorial(Guid caso)
        => Ok(await _mediator.Send(new ObtenerHistorialCasoQuery(caso)));

    // POST /api/casos
    [HttpPost]
    public async Task<IActionResult> Post([FromBody] AbrirCasoCommand command)
        => Ok(await _mediator.Send(command));

    // PATCH /api/casos
    [HttpPatch]
    public async Task<IActionResult> Patch([FromBody] ActualizarCasoCommand command)
        => Ok(await _mediator.Send(command));
}
