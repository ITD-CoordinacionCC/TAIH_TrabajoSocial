using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Avisos que otros módulos (Urgencias, Piso...) nos envían.
// POST idempotente por claveOrigen: misma clave -> 200 con el mismo folio; nueva -> 201.
[ApiController]
[Route("api/externa/v1/avisos")]
public class AvisosExternosController : ControllerBase
{
    private readonly IMediator _mediator;
    public AvisosExternosController(IMediator mediator) => _mediator = mediator;

    [HttpPost]
    public async Task<IActionResult> Post([FromBody] SobreUno<AvisoExternoRequest> sobre)
    {
        var datos = sobre?.Data?.Attributes;
        if (datos is null)
            return StatusCode(400, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "400", mensaje = "Cuerpo inválido (se espera data.attributes)" }));

        var r = await _mediator.Send(new RegistrarAvisoExternoCommand(datos));
        var status = int.TryParse(r?.Codigo, out var c) ? c : 500;

        if (status != 200 && status != 201)
            return StatusCode(status, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = r?.Codigo, mensaje = r?.Mensaje }));

        return StatusCode(status, JsonApi.One(TipoRecurso.Aviso,
            new AvisoExternoCreadoDto { FolioAviso = r!.FolioAviso, Estado = r.Estado }));
    }
}
