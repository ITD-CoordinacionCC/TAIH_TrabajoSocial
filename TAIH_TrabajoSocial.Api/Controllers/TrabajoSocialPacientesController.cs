using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Servicios que EXPONEMOS a otros módulos (contrato por UUID de paciente).
[ApiController]
[Route("api/trabajo-social/pacientes")]
public class TrabajoSocialPacientesController : ControllerBase
{
    private readonly IMediator _mediator;
    public TrabajoSocialPacientesController(IMediator mediator) => _mediator = mediator;

    // GET /api/trabajo-social/pacientes/{pacienteId}/derechohabiencia   (Farmacia / Almacén)
    [HttpGet("{pacienteId:guid}/derechohabiencia")]
    public async Task<IActionResult> GetDerechohabiencia(Guid pacienteId)
    {
        var dto = await _mediator.Send(new ObtenerDerechohabienciaExternaQuery(pacienteId));
        return dto is null ? NotFound() : Ok(dto);
    }
}
