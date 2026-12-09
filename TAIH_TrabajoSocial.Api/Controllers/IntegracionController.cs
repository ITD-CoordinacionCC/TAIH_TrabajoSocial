using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Integración: lo que CONSUMIMOS de otros módulos. Hoy responde datos SIMULADOS (stubs).
[ApiController]
[Route("api/[controller]")]
public class IntegracionController : ControllerBase
{
    private readonly IMediator _mediator;
    public IntegracionController(IMediator mediator) => _mediator = mediator;

    // GET /api/integracion/paciente/1001                         (CU-32)
    [HttpGet("paciente/{idPaciente:int}")]
    public async Task<IActionResult> DatosPaciente(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerDatosPacienteQuery(idPaciente)));

    // GET /api/integracion/paciente/1001/clinica                 (CU-33)
    [HttpGet("paciente/{idPaciente:int}/clinica")]
    public async Task<IActionResult> InfoClinica(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerInfoClinicaQuery(idPaciente)));

    // GET /api/integracion/paciente/1001/citas                   (CU-35)
    [HttpGet("paciente/{idPaciente:int}/citas")]
    public async Task<IActionResult> Citas(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerCitasQuery(idPaciente)));

    // GET /api/integracion/paciente/1001/programacion-quirurgica (CU-36)
    [HttpGet("paciente/{idPaciente:int}/programacion-quirurgica")]
    public async Task<IActionResult> ProgramacionQuirurgica(int idPaciente)
        => Ok(await _mediator.Send(new ObtenerProgramacionQuirurgicaQuery(idPaciente)));
}
