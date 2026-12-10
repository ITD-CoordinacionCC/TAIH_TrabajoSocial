using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarQuejaDto
{
    public int? Paciente { get; init; }
    [Required] [StringLength(80)] public string? TipoIncidente { get; init; }
    [Required] [StringLength(120)] public string? AreaInvolucrada { get; init; }
    [StringLength(250)] public string? Involucrados { get; init; }
    [Required] public bool? Anonima { get; init; }
    [Required] public DateTime? FechaIncidente { get; init; }
}
