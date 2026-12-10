using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarEgresoSinRedDto
{
    [Required] public EstadoApoyo? Estado { get; init; }
    [StringLength(500)] public string? Pendientes { get; init; }
    [StringLength(500)] public string? AlternativaInterna { get; init; }
    [StringLength(500)] public string? Traslado { get; init; }
    public DateTime? FechaEgreso { get; init; }
}
