using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Consulta Externa ENV-001: paciente + vigencia de derechos.
[ApiController]
[Route("api/externa/v1/pacientes")]
public class ExternaPacientesController : ControllerBase
{
    private readonly IMediator _mediator;
    public ExternaPacientesController(IMediator mediator) => _mediator = mediator;

    // GET /api/externa/v1/pacientes?curp=...  (lista con 0 o 1)
    [HttpGet]
    public async Task<IActionResult> PorCurp([FromQuery] string curp)
    {
        var dto = await _mediator.Send(new ObtenerPacienteExternoPorCurpQuery(curp));
        return dto is null ? NotFound() : Ok(JsonApi.One("paciente", dto));
    }

    // GET /api/externa/v1/pacientes/{clave}
    [HttpGet("{clave:guid}")]
    public async Task<IActionResult> PorClave(Guid clave)
    {
        var dto = await _mediator.Send(new ObtenerPacienteExternoPorClaveQuery(clave));
        return dto is null ? NotFound() : Ok(JsonApi.One("paciente", dto));
    }
}
