namespace TAIH_TrabajoSocial.Domain;

// Lo que nos devuelve Expediente (CU-32). A nosotros sí nos dan contacto.
public class ExpedientePacienteDto
{
    public Guid PacienteUuid { get; set; }
    public string? NumeroExpediente { get; set; }
    public string? Nombre { get; set; }
    public string? ApellidoPaterno { get; set; }
    public string? ApellidoMaterno { get; set; }
    public string? Curp { get; set; }
    public string? FechaNacimiento { get; set; }
    public string? Sexo { get; set; }
    public bool Fallecido { get; set; }
    public ContactoDto? Contacto { get; set; }
}
public class ContactoDto
{
    public string? Telefono { get; set; }
    public PersonaResponsableDto? PersonaResponsable { get; set; }
}
public class PersonaResponsableDto
{
    public string? Nombre { get; set; }
    public string? Telefono { get; set; }
}

// Lo que nos devuelve Quirófano (CU-36): programa quirúrgico del día.
public class CirugiaDto
{
    public string? FolioCirugia { get; set; }
    public Guid PacienteUuid { get; set; }
    public string? ClaveSala { get; set; }
    public string? Procedimiento { get; set; }
    public string? InicioProgramado { get; set; }
    public string? FinProgramado { get; set; }
    public string? Estado { get; set; }
}

// Nuestra nota social que mandamos a Expediente.
public class NotaSocialRequest
{
    public string ModuloOrigen { get; set; } = "TS";
    public string? FolioReferencia { get; set; }                 // empieza con "TS-", máx. 30
    public Guid PacienteUuid { get; set; }
    public string TipoDocumento { get; set; } = "NOTA_TRABAJO_SOCIAL";
    public Guid? AutorPersonalUuid { get; set; }
    public DateTime FechaDocumento { get; set; }                 // AAAA-MM-DD
    public string? Titulo { get; set; }
    public string? Contenido { get; set; }
}

// Sobre JSON:API para parsear lo que devuelven los otros módulos.
public class SobreUno<T> { public SobreData<T>? Data { get; set; } }
public class SobreLista<T> { public List<SobreData<T>>? Data { get; set; } }
public class SobreData<T> { public string? Type { get; set; } public T? Attributes { get; set; } }
