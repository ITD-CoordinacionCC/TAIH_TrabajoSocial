namespace TAIH_TrabajoSocial.Domain;

// Respuesta estándar de los SP de escritura: SELECT 'codigo','mensaje'.
// Los POST que CREAN un registro agregan 'folio' (el uuid nuevo), para que
// quien lo creó (p.ej. otro módulo) lo guarde y consulte después.
public class RespuestaEntity
{
    public string? codigo { get; set; }
    public string? mensaje { get; set; }
    public Guid? folio { get; set; }
}
