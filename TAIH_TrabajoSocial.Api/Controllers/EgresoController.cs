using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class EgresoController : ControllerBase
{
    private readonly IMediator _mediator;
    public EgresoController(IMediator mediator) => _mediator = mediator;

    [HttpGet("paciente/{idPaciente:int}")]               // CU-44
    public async Task<IActionResult> GetPorPaciente(int idPaciente)
    {
        var dto = await _mediator.Send(new ObtenerEstadoEgresoQuery(idPaciente));
        return dto is null ? NotFound() : Ok(JsonApi.One("egreso", dto));
    }
}
