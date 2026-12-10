using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarPlanEgresoDto
{
    [Required] public DateTime? FechaProbableAlta { get; init; }
    [Required] [StringLength(1000)] public string? Necesidades { get; init; }
    [Required] [StringLength(1000)] public string? Acciones { get; init; }
}
