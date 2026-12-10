using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarFormatoEgresoRnDto
{
    [Required] public int? PacienteMadre { get; init; }
    [Required] public int? PacienteBebe { get; init; }
    [Required] [StringLength(50)] public string? SolicitadoPor { get; init; }
    [Required] [StringLength(200)] public string? QuienRecibe { get; init; }
}
