using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Piso/Urgencias -> crear una solicitud de intervención (idempotente por folioReferencia).
public record RegistrarSolicitudIntervencionCommand(SolicitudIntervencionRequest Datos)
    : IRequest<SolicitudIntervencionResultadoEntity?>;

public class RegistrarSolicitudIntervencionHandler
    : IRequestHandler<RegistrarSolicitudIntervencionCommand, SolicitudIntervencionResultadoEntity?>
{
    private static readonly HashSet<string> Tipos = new(StringComparer.OrdinalIgnoreCase)
    {
        "SIN_RESPONSABLE", "PROBLEMA_ECONOMICO", "TRASLADO", "EQUIPO_MEDICO_CASA",
        "PACIENTE_NO_IDENTIFICADO", "SOSPECHA_ABANDONO_VIOLENCIA", "SEGUIMIENTO_ALTA",
        "DEFUNCION", "OTRO"
    };

    private readonly IRepositoryWrite _write;
    public RegistrarSolicitudIntervencionHandler(IRepositoryWrite write) => _write = write;

    public Task<SolicitudIntervencionResultadoEntity?> Handle(
        RegistrarSolicitudIntervencionCommand c, CancellationToken ct)
    {
        var d = c.Datos;

        if (string.IsNullOrWhiteSpace(d.ModuloOrigen))
            return Invalida("El módulo de origen es obligatorio");
        if (string.IsNullOrWhiteSpace(d.FolioReferencia))
            return Invalida("El folioReferencia es obligatorio");
        if (string.IsNullOrWhiteSpace(d.TipoIntervencion) || !Tipos.Contains(d.TipoIntervencion))
            return Invalida("tipoIntervencion inválido");

        // Prioridad: default NORMAL; solo NORMAL/URGENTE.
        var prioridad = string.IsNullOrWhiteSpace(d.Prioridad) ? "NORMAL" : d.Prioridad.ToUpperInvariant();
        if (prioridad != "NORMAL" && prioridad != "URGENTE")
            return Invalida("prioridad inválida (NORMAL u URGENTE)");

        return _write.SolicitudesIntervencion.Registrar(new SolicitudIntervencionRequest
        {
            ModuloOrigen = d.ModuloOrigen.Trim().ToUpperInvariant(),
            FolioReferencia = d.FolioReferencia.Trim(),
            PacienteUuid = d.PacienteUuid,
            SolicitanteUuid = d.SolicitanteUuid,
            TipoIntervencion = d.TipoIntervencion.ToUpperInvariant(),
            Motivo = d.Motivo,
            Prioridad = prioridad,
            Habitacion = d.Habitacion,
            Cama = d.Cama
        });
    }

    private static Task<SolicitudIntervencionResultadoEntity?> Invalida(string mensaje)
        => Task.FromResult<SolicitudIntervencionResultadoEntity?>(
            new SolicitudIntervencionResultadoEntity { Codigo = "400", Mensaje = mensaje });
}
