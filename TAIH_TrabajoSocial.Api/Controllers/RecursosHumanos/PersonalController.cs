using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

// QX-05: servicio expuesto a Quirófano para validar a una persona del personal.
[ApiController]
[Route("api/personal")]
public class PersonalController : ControllerBase
{
    private readonly IMediator _mediator;
    public PersonalController(IMediator mediator) => _mediator = mediator;

    // GET /api/personal/{personalUuid}  -> 404 si no existe
    [HttpGet("{personalUuid:guid}")]
    public async Task<IActionResult> Get(Guid personalUuid)
        => this.ARecursoHttp(TipoRecurso.Personal, await _mediator.Send(new ObtenerPersonalQuery(personalUuid)));
}
