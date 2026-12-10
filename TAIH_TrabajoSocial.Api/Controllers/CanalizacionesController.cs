using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Consulta Externa ENV-002: recibir la canalización de un paciente.
[ApiController]
[Route("api/externa/v1/canalizaciones")]
public class CanalizacionesController : ControllerBase
{
    private readonly IMediator _mediator;
    public CanalizacionesController(IMediator mediator) => _mediator = mediator;

    [HttpPost]
    public async Task<IActionResult> Post([FromBody] CanalizacionRequest datos)
    {
        var r = await _mediator.Send(new RegistrarCanalizacionCommand(datos));
        if (r?.codigo != "201")
            return StatusCode(int.TryParse(r?.codigo, out var c) ? c : 500, JsonApi.One("respuesta", r));

        var dto = new CanalizacionResultDto
        {
            FolioSolicitud = r.folio,
            Estado = "SOLICITADA",
            FechaSolicitud = DateTime.UtcNow
        };
        return StatusCode(201, JsonApi.One("canalizacion", dto));
    }
}
