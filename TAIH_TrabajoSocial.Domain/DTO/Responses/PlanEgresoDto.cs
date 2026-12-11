using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class PlanEgresoDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public DateTime? FechaProbableAlta { get; init; }
    public string? Necesidades { get; init; }
    public string? Acciones { get; init; }
    public string? Estado { get; init; }
    public string? Pendientes { get; init; }
    public string? AlternativaInterna { get; init; }
    public string? Traslado { get; init; }
    public DateTime? FechaEgreso { get; init; }
    public string? FolioSolicitudEquipo { get; init; }   // CU-18: folio de la solicitud de equipo a Almacén
}
