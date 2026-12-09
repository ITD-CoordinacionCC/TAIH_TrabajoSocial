using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ValoracionesController : ControllerBase
{
    private readonly IMediator _mediator;
    public ValoracionesController(IMediator mediator) => _mediator = mediator;

    // POST /api/valoraciones
    [HttpPost]
    public async Task<IActionResult> Post([FromBody] RegistrarValoracionCommand command)
        => Ok(await _mediator.Send(command));
}
