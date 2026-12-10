using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PacientesController : ControllerBase
{
    private readonly IMediator _mediator;
    public PacientesController(IMediator mediator) => _mediator = mediator;

    [HttpGet("{idPaciente:int}")]
    public async Task<IActionResult> Get(int idPaciente)
        => Ok(JsonApi.Many("paciente", await _mediator.Send(new ObtenerPacienteQuery(idPaciente))));

    [HttpGet("{idPaciente:int}/derechohabiencia")]
    public async Task<IActionResult> GetDerechohabiencia(int idPaciente)
        => Ok(JsonApi.Many("derechohabiencia", await _mediator.Send(new ObtenerDerechohabienciaQuery(idPaciente))));

    [HttpPost("derechohabiencia")]
    public async Task<IActionResult> PostDerechohabiencia([FromBody] RegistrarDerechohabienciaCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));

    // QX-06 (Quirófano): identidad del paciente por UUID. consentimientos va vacío.
    [HttpGet("{pacienteUuid:guid}/identidad-consentimiento")]
    public async Task<IActionResult> GetIdentidad(Guid pacienteUuid, [FromQuery] string? folioReferencia)
    {
        var dto = await _mediator.Send(new ObtenerIdentidadQuery(pacienteUuid));
        return dto is null ? NotFound() : Ok(JsonApi.One("identidadConsentimiento", dto));
    }
}
