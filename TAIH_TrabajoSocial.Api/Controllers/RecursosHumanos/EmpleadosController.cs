using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Recursos Humanos: expediente, alta, baja y movimientos del personal.
[ApiController]
[Route("api/[controller]")]
public class EmpleadosController : ControllerBase
{
    private readonly IMediator _mediator;
    public EmpleadosController(IMediator mediator) => _mediator = mediator;

    // RH-01: GET /api/empleados?area=&estado=Activo
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] Guid? area, [FromQuery] string? estado)
        => Ok(JsonApi.Many(TipoRecurso.Empleado, await _mediator.Send(new ObtenerEmpleadosQuery(area, estado))));

    // RH-11: GET /api/empleados/{uuid}
    [HttpGet("{uuid:guid}")]
    public async Task<IActionResult> GetPorUuid(Guid uuid)
        => this.ARecursoHttp(TipoRecurso.Empleado, await _mediator.Send(new ObtenerEmpleadoQuery(uuid)));

    // RH-12: GET /api/empleados/{uuid}/validacion?area=
    [HttpGet("{uuid:guid}/validacion")]
    public async Task<IActionResult> Validar(Guid uuid, [FromQuery] Guid? area)
        => Ok(JsonApi.One(TipoRecurso.ValidacionPersonal, await _mediator.Send(new ValidarPersonalQuery(uuid, area))));

    // RH-10: GET /api/empleados/modulo/{area}  (get_personal_x_modulo)
    [HttpGet("modulo/{area:guid}")]
    public async Task<IActionResult> GetPorModulo(Guid area)
        => Ok(JsonApi.Many(TipoRecurso.PersonalModulo, await _mediator.Send(new ObtenerPersonalModuloQuery(area))));

    // CU-45: GET /api/empleados/trabajadores-sociales?fecha=2026-12-09
    [HttpGet("trabajadores-sociales")]
    public async Task<IActionResult> GetTrabajadoresSociales([FromQuery] DateTime? fecha)
        => Ok(JsonApi.Many(TipoRecurso.TrabajadorSocial, await _mediator.Send(new ObtenerTrabajadoresSocialesQuery(fecha))));

    // RH-09: GET /api/empleados/{uuid}/movimientos
    [HttpGet("{uuid:guid}/movimientos")]
    public async Task<IActionResult> GetMovimientos(Guid uuid)
        => Ok(JsonApi.Many(TipoRecurso.Movimiento, await _mediator.Send(new ObtenerMovimientosQuery(uuid))));

    // RH-07: POST /api/empleados
    [HttpPost]
    public async Task<IActionResult> Alta([FromBody] AltaEmpleadoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // RH-01: PATCH /api/empleados
    [HttpPatch]
    public async Task<IActionResult> Actualizar([FromBody] ActualizarEmpleadoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // RH-08: POST /api/empleados/baja
    [HttpPost("baja")]
    public async Task<IActionResult> Baja([FromBody] BajaEmpleadoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));

    // RH-09: POST /api/empleados/movimientos
    [HttpPost("movimientos")]
    public async Task<IActionResult> RegistrarMovimiento([FromBody] RegistrarMovimientoCommand command)
        => this.ARespuestaHttp(await _mediator.Send(command));
}
