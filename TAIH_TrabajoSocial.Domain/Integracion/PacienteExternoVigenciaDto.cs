namespace TAIH_TrabajoSocial.Domain;

// Consulta Externa ENV-001: paciente + vigencia de derechos.
public class PacienteExternoVigenciaDto
{
    public Guid Clave { get; set; }
    public string? Curp { get; set; }
    public string? Nombre { get; set; }
    public string? PrimerApellido { get; set; }
    public string? SegundoApellido { get; set; }
    public string? FechaNacimiento { get; set; }   // yyyy-MM-dd
    public string? Sexo { get; set; }              // HOMBRE / MUJER
    public VigenciaDerechosDto VigenciaDerechos { get; set; } = new();
}

public class VigenciaDerechosDto
{
    public bool Vigente { get; set; }
    public string? VigenteHasta { get; set; }
}

// Forma plana para que Dapper mapee directo del SP; luego se arma el DTO anidado.
public class PacienteExternoFlat
{
    public Guid Clave { get; set; }
    public string? Curp { get; set; }
    public string? Nombre { get; set; }
    public string? PrimerApellido { get; set; }
    public string? SegundoApellido { get; set; }
    public string? FechaNacimiento { get; set; }
    public string? Sexo { get; set; }
    public bool Vigente { get; set; }
    public string? VigenteHasta { get; set; }
}
