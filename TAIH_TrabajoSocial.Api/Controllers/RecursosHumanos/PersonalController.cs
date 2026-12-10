using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// QX-05 (Quirófano): valida una persona por uuid.
// Piso: lista personal por rol.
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

    // GET /api/personal?rol=ENFERMERIA  -> lista (Piso). Sin rol => todo el personal activo.
    [HttpGet]
    public async Task<IActionResult> GetPorRol([FromQuery] string? rol)
        => Ok(JsonApi.Many(TipoRecurso.Personal, await _mediator.Send(new ObtenerPersonalPorRolQuery(rol))));
}
