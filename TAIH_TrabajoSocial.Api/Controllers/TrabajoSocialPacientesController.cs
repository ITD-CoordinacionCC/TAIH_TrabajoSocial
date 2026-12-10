using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Servicio EXPUESTO (Farmacia/Almacén): derechohabiencia por UUID de paciente.
[ApiController]
[Route("api/trabajo-social/pacientes")]
public class TrabajoSocialPacientesController : ControllerBase
{
    private readonly IMediator _mediator;
    public TrabajoSocialPacientesController(IMediator mediator) => _mediator = mediator;

    [HttpGet("{pacienteId:guid}/derechohabiencia")]
    public async Task<IActionResult> GetDerechohabiencia(Guid pacienteId)
    {
        var dto = await _mediator.Send(new ObtenerDerechohabienciaExternaQuery(pacienteId));
        return dto is null ? NotFound() : Ok(JsonApi.One("derechohabiencia", dto));
    }
}
