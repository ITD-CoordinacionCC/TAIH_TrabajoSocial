using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarGestionDonadoresDto
{
    [Required] [StringLength(60)] public string? CirugiaRef { get; init; }
    [Required] public int? DonadoresRequeridos { get; init; }
    [Required] public DateTime? FechaLimite { get; init; }
}
