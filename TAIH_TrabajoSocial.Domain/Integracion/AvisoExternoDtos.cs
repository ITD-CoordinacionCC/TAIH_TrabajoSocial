namespace TAIH_TrabajoSocial.Domain;

// Otros módulos (Urgencias...) -> POST /api/externa/v1/avisos (lo que nos mandan).
public class AvisoExternoRequest
{
    public string? ModuloOrigen { get; set; }        // URG, PH...
    public Guid? ClaveOrigen { get; set; }            // uuid único del emisor (idempotencia)
    public string? FolioReferencia { get; set; }
    public string? TipoAviso { get; set; }            // RECHAZO_INGRESO, DEFUNCION, CASO_MEDICO_LEGAL...
    public Guid? PacienteUuid { get; set; }           // null si no está identificado
    public string? Motivo { get; set; }               // NO_VIGENTE / NO_REGISTRADO (en RECHAZO_INGRESO)
    public string? Descripcion { get; set; }
    public Guid? PersonalUuid { get; set; }
    public DateTime? FechaAviso { get; set; }
    public DateTime? FechaDefuncion { get; set; }     // solo DEFUNCION
    public bool? RequiereMinisterioPublico { get; set; } // solo CASO_MEDICO_LEGAL
}

// Respuesta al recibir (o idempotente).
public class AvisoExternoCreadoDto
{
    public string? FolioAviso { get; set; }
    public string? Estado { get; set; }
}

// Lo que devuelve el SP post_aviso_externo.
public class AvisoExternoResultadoEntity
{
    public string? Codigo { get; set; }     // "201" recibido, "200" ya existía, "400" inválido
    public string? Mensaje { get; set; }
    public string? FolioAviso { get; set; }
    public string? Estado { get; set; }
    public bool Creada { get; set; }
}

// Fila completa de un aviso (para la bandeja del frontend).
public class AvisoExternoEntity
{
    public string? FolioAviso { get; set; }
    public Guid? ClaveOrigen { get; set; }
    public string? ModuloOrigen { get; set; }
    public string? FolioReferencia { get; set; }
    public string? TipoAviso { get; set; }
    public Guid? PacienteUuid { get; set; }
    public string? Motivo { get; set; }
    public string? Descripcion { get; set; }
    public Guid? PersonalUuid { get; set; }
    public DateTime? FechaAviso { get; set; }
    public DateTime? FechaDefuncion { get; set; }
    public bool? RequiereMinisterioPublico { get; set; }
    public string? Estado { get; set; }
    public DateTime? FechaCreacion { get; set; }
}
