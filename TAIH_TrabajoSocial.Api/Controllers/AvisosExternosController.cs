using MediatR;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using TAIH_TrabajoSocial.Api.Hubs;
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
    private readonly IHubContext<NotificacionesHub> _hub;
    public AvisosExternosController(IMediator mediator, IHubContext<NotificacionesHub> hub)
    {
        _mediator = mediator;
        _hub = hub;
    }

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

        // Tiempo real: solo al CREAR (201), no en reintentos idempotentes (200).
        if (status == 201)
            await _hub.Clients.All.SendAsync("nuevaNotificacion", new NotificacionTiempoReal(
                "aviso", r!.FolioAviso, datos.ModuloOrigen,
                $"Nuevo aviso: {datos.TipoAviso}", DateTime.UtcNow));

        return StatusCode(status, JsonApi.One(TipoRecurso.Aviso,
            new AvisoExternoCreadoDto { FolioAviso = r!.FolioAviso, Estado = r.Estado }));
    }

    // GET /api/externa/v1/avisos  -> bandeja (lista de avisos recibidos)
    [HttpGet]
    public async Task<IActionResult> Listar()
        => Ok(JsonApi.Many(TipoRecurso.Aviso, await _mediator.Send(new ListarAvisosQuery())));
}
