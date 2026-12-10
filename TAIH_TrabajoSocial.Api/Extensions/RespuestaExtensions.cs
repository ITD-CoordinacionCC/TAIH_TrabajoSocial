using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api;

// Respuestas en el formato JSON:API del equipo ({ data: { type, attributes } })
// pero con el código HTTP real que regresa el SP (201, 400, 404, 409...).
public static class RespuestaExtensions
{
    private const int ErrorServidor = StatusCodes.Status500InternalServerError;

    // Escrituras: el 'codigo' del SP se vuelve el status HTTP.
    public static IActionResult ARespuestaHttp(this ControllerBase controller, RespuestaEntity? respuesta)
    {
        var status = int.TryParse(respuesta?.codigo, out var codigo) ? codigo : ErrorServidor;
        return controller.StatusCode(status, JsonApi.One(TipoRecurso.Respuesta, respuesta));
    }

    // Consulta de un solo registro: 404 cuando no existe.
    public static IActionResult ARecursoHttp<T>(this ControllerBase controller, string tipo, T? dato) where T : class
        => dato is null ? controller.NotFound() : controller.Ok(JsonApi.One(tipo, dato));
}
