using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Servicio EXPUESTO a Quirófano (QX-05): validar una persona del personal.
// Responde en formato JSON:API { data: { type, attributes } }.
[ApiController]
[Route("api/personal")]
public class PersonalController : ControllerBase
{
    private readonly IMediator _mediator;
    public PersonalController(IMediator mediator) => _mediator = mediator;

    // GET /api/personal/{personalUuid}
    [HttpGet("{personalUuid:guid}")]
    public async Task<IActionResult> Get(Guid personalUuid)
    {
        var dto = await _mediator.Send(new ObtenerPersonalQuery(personalUuid));
        if (dto is null) return NotFound();

        return Ok(new JsonApiResponse<PersonalDto>
        {
            Data = new JsonApiData<PersonalDto> { Type = "personal", Attributes = dto }
        });
    }
}
