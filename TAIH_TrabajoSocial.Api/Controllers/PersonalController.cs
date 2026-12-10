using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Servicio EXPUESTO a Quirófano (QX-05): validar una persona del personal.
[ApiController]
[Route("api/personal")]
public class PersonalController : ControllerBase
{
    private readonly IMediator _mediator;
    public PersonalController(IMediator mediator) => _mediator = mediator;

    [HttpGet("{personalUuid:guid}")]
    public async Task<IActionResult> Get(Guid personalUuid)
    {
        var dto = await _mediator.Send(new ObtenerPersonalQuery(personalUuid));
        return dto is null ? NotFound() : Ok(JsonApi.One("personal", dto));
    }
}
