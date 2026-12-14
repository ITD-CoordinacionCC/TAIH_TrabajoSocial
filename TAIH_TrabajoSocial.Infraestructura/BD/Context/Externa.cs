using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Externa : IExterna
{
    private readonly DatabaseConfig _db;
    public Externa(DatabaseConfig db) => _db = db;

    public Task<IdentidadConsentimientoDto?> GetIdentidad(Guid uuid)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        return _db.GetSingleData<IdentidadConsentimientoDto>("get_identidad_x_uuid", p);
    }

    public Task<List<DerechohabienciaVigenciaDto>> GetDerechohabiencias(string? curp, string? numeroAfiliacion)
    {
        var p = new DynamicParameters();
        p.Add("@curp", curp);
        p.Add("@numero_afiliacion", numeroAfiliacion);
        return _db.GetData<DerechohabienciaVigenciaDto>("get_derechohabiencias", p);
    }

    public async Task<PacienteExternoVigenciaDto?> GetPacientePorCurp(string curp)
    {
        var p = new DynamicParameters();
        p.Add("@curp", curp);
        return Map(await _db.GetSingleData<PacienteExternoFlat>("get_paciente_externo_x_curp", p));
    }

    public async Task<PacienteExternoVigenciaDto?> GetPacientePorClave(Guid clave)
    {
        var p = new DynamicParameters();
        p.Add("@clave", clave);
        return Map(await _db.GetSingleData<PacienteExternoFlat>("get_paciente_externo_x_clave", p));
    }

    private static PacienteExternoVigenciaDto? Map(PacienteExternoFlat? f)
        => f is null ? null : new PacienteExternoVigenciaDto
        {
            Clave = f.Clave, Curp = f.Curp, Nombre = f.Nombre,
            // CE no admite null aquí; TS guarda el nombre completo en "nombre", sin apellidos separados.
            PrimerApellido = f.PrimerApellido ?? "", SegundoApellido = f.SegundoApellido,
            FechaNacimiento = f.FechaNacimiento, Sexo = f.Sexo,
            VigenciaDerechos = new VigenciaDerechosDto { Vigente = f.Vigente, VigenteHasta = f.VigenteHasta }
        };
}
