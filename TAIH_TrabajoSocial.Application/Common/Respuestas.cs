using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Respuestas que el handler regresa sin ir a la BD cuando la entrada no es válida.
public static class Respuestas
{
    public static Task<RespuestaEntity?> Invalida(string mensaje)
        => Task.FromResult<RespuestaEntity?>(new RespuestaEntity
        {
            codigo = CodigoRespuesta.SolicitudInvalida,
            mensaje = mensaje
        });
}
