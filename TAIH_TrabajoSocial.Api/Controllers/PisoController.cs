using System;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application.TrabajoSocial;

namespace TAIH_TrabajoSocial.Api.TrabajoSocial;

[ApiController]
[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
[Authorize(Policy = "TrabajoSocial.FormatoPiso")]
[Route("api/trabajo-social/piso")]
public sealed class PisoController(IMediator mediator) : ControllerBase
{
    [HttpGet("formatos-egreso-rn/{uuid:guid}/pdf")]
    public async Task<IActionResult> FormatoPdf(Guid uuid, CancellationToken ct)
    {
        var formato = await mediator.Send(new FormatoPisoQuery(uuid), ct);
        return formato is null ? NotFound() : TrabajoSocialController.ArchivoFormato(formato);
    }
}
