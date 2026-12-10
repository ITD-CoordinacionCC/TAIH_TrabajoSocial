using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Expuesto a Expediente: TS es dueño de la derechohabiencia.
[ApiController]
[Route("api/derechohabiencias")]
public class DerechohabienciasController : ControllerBase
{
    private readonly IMediator _mediator;
    public DerechohabienciasController(IMediator mediator) => _mediator = mediator;

    // GET /api/derechohabiencias?curp=&numeroAfiliacion=
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] string? curp, [FromQuery] string? numeroAfiliacion)
        => Ok(JsonApi.Many("derechohabiencia",
               await _mediator.Send(new ObtenerDerechohabienciasQuery(curp, numeroAfiliacion))));
}
