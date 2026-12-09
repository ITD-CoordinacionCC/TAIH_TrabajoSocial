using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class EstudiosController : ControllerBase
{
    private readonly IMediator _mediator;
    public EstudiosController(IMediator mediator) => _mediator = mediator;

    // POST /api/estudios
    [HttpPost]
    public async Task<IActionResult> Post([FromBody] RegistrarEstudioCommand command)
        => Ok(await _mediator.Send(command));
}
