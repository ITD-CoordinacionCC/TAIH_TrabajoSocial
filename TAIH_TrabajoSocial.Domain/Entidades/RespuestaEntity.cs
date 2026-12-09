namespace TAIH_TrabajoSocial.Domain;

// Respuesta estándar de los SP de escritura: SELECT 'codigo','mensaje'.
public class RespuestaEntity
{
    public string? codigo { get; set; }
    public string? mensaje { get; set; }
}
