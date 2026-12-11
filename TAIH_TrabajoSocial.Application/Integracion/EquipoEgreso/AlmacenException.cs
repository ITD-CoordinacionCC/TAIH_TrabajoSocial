namespace TAIH_TrabajoSocial.Application;

// Se lanza cuando Almacén responde 4xx/5xx CON cuerpo (p. ej. 409 folio duplicado, 400 validación).
// Permite que el controller propague el motivo real al front en vez de degradar a "no disponible".
public class AlmacenException : Exception
{
    public int Status { get; }
    public string? Cuerpo { get; }

    public AlmacenException(int status, string? cuerpo) : base($"Almacén respondió {status}")
    {
        Status = status;
        Cuerpo = cuerpo;
    }
}
