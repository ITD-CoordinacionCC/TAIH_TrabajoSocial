using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ValoracionesController : ControllerBase
{
    private readonly IMediator _mediator;
    public ValoracionesController(IMediator mediator) => _mediator = mediator;

    [HttpPost]
    public async Task<IActionResult> Post([FromBody] RegistrarValoracionCommand command)
        => Ok(JsonApi.One("respuesta", await _mediator.Send(command)));
}
