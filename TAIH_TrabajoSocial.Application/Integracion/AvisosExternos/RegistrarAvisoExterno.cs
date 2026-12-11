using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Urgencias/otros -> registrar un aviso (idempotente por claveOrigen).
public record RegistrarAvisoExternoCommand(AvisoExternoRequest Datos)
    : IRequest<AvisoExternoResultadoEntity?>;

public class RegistrarAvisoExternoHandler
    : IRequestHandler<RegistrarAvisoExternoCommand, AvisoExternoResultadoEntity?>
{
    private static readonly HashSet<string> Tipos = new(StringComparer.OrdinalIgnoreCase)
    {
        "RECHAZO_INGRESO", "PACIENTE_NO_IDENTIFICADO", "SIN_RESPONSABLE",
        "PACIENTE_VULNERABLE", "DEFUNCION", "CASO_MEDICO_LEGAL"
    };

    private readonly IRepositoryWrite _write;
    public RegistrarAvisoExternoHandler(IRepositoryWrite write) => _write = write;

    public Task<AvisoExternoResultadoEntity?> Handle(RegistrarAvisoExternoCommand c, CancellationToken ct)
    {
        var d = c.Datos;

        if (string.IsNullOrWhiteSpace(d.ModuloOrigen))
            return Invalido("El módulo de origen es obligatorio");
        if (d.ClaveOrigen is null || d.ClaveOrigen == Guid.Empty)
            return Invalido("claveOrigen es obligatorio (uuid del emisor)");
        if (string.IsNullOrWhiteSpace(d.TipoAviso) || !Tipos.Contains(d.TipoAviso))
            return Invalido("tipoAviso inválido");

        return _write.AvisosExternos.Registrar(new AvisoExternoRequest
        {
            ModuloOrigen = d.ModuloOrigen.Trim().ToUpperInvariant(),
            ClaveOrigen = d.ClaveOrigen,
            FolioReferencia = d.FolioReferencia,
            TipoAviso = d.TipoAviso.ToUpperInvariant(),
            PacienteUuid = d.PacienteUuid,
            Motivo = d.Motivo,
            Descripcion = d.Descripcion,
            PersonalUuid = d.PersonalUuid,
            FechaAviso = d.FechaAviso,
            FechaDefuncion = d.FechaDefuncion,
            RequiereMinisterioPublico = d.RequiereMinisterioPublico
        });
    }

    private static Task<AvisoExternoResultadoEntity?> Invalido(string mensaje)
        => Task.FromResult<AvisoExternoResultadoEntity?>(
            new AvisoExternoResultadoEntity { Codigo = "400", Mensaje = mensaje });
}
