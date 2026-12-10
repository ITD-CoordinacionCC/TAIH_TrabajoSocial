using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

// CU-41: servicio que exponemos a los demás módulos (get_estatus_social).
[ApiController]
[Route("api/estatus-social")]
public class EstatusSocialController : ControllerBase
{
    private readonly IMediator _mediator;
    public EstatusSocialController(IMediator mediator) => _mediator = mediator;

    // GET /api/estatus-social/1001  -> siempre 200; "sin registro" no es error.
    [HttpGet("{idPaciente:int}")]
    public async Task<IActionResult> Get(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerEstatusSocialQuery(idPaciente)));
}
