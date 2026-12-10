using System.ComponentModel.DataAnnotations;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application.TrabajoSocial;

namespace TAIH_TrabajoSocial.Api.TrabajoSocial;

[ApiController]
[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
[Authorize(Policy = "TrabajoSocial.DictamenQuirofano")]
[Route("api/trabajo-social/quirofano")]
public sealed class QuirofanoController(IMediator mediator) : ControllerBase
{
    [HttpGet("dictamen")]
    public async Task<IActionResult> Dictamen(
        [FromQuery, Range(1, int.MaxValue)] int paciente,
        [FromQuery, Required, StringLength(60)] string cirugiaRef, CancellationToken ct)
    {
        var resultado = await mediator.Send(new DictamenQuirofanoQuery(paciente, cirugiaRef), ct);
        return resultado is null ? NotFound() : Ok(resultado);
    }
}
