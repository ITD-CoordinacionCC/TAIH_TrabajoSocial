using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PacientesController : ControllerBase
{
    private readonly IMediator _mediator;
    public PacientesController(IMediator mediator) => _mediator = mediator;

    // GET /api/pacientes/1001
    [HttpGet("{idPaciente:int}")]
    public async Task<IActionResult> Get(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerPacienteQuery(idPaciente)));

    // GET /api/pacientes/1001/derechohabiencia
    [HttpGet("{idPaciente:int}/derechohabiencia")]
    public async Task<IActionResult> GetDerechohabiencia(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerDerechohabienciaQuery(idPaciente)));

    // POST /api/pacientes/derechohabiencia
    [HttpPost("derechohabiencia")]
    public async Task<IActionResult> PostDerechohabiencia([FromBody] RegistrarDerechohabienciaCommand command)
        => Ok(await _mediator.Send(command));
}
