using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class EgresoController : ControllerBase
{
    private readonly IMediator _mediator;
    public EgresoController(IMediator mediator) => _mediator = mediator;

    // GET /api/egreso/paciente/1001       (CU-44: estado del egreso social)
    [HttpGet("paciente/{idPaciente:int}")]
    public async Task<IActionResult> GetPorPaciente(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerEstadoEgresoQuery(idPaciente)));
}
