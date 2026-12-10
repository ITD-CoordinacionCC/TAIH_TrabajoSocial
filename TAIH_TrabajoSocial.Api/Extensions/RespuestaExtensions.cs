using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api;

// Convierte la respuesta del SP ('codigo','mensaje') en el código HTTP correcto
// (201, 400, 404, 409...) en lugar de regresar siempre 200.
public static class RespuestaExtensions
{
    private const int ErrorServidor = StatusCodes.Status500InternalServerError;

    public static IActionResult ARespuestaHttp(this ControllerBase controller, RespuestaEntity? respuesta)
    {
        var status = int.TryParse(respuesta?.codigo, out var codigo) ? codigo : ErrorServidor;
        return controller.StatusCode(status, respuesta);
    }

    // Para consultas de un solo registro: 404 cuando no existe.
    public static IActionResult ARespuestaHttp<T>(this ControllerBase controller, T? dato) where T : class
        => dato is null ? controller.NotFound() : controller.Ok(dato);
}
