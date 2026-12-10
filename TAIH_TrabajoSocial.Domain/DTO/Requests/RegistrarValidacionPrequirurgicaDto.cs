using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarValidacionPrequirurgicaDto
{
    [Required] public int? Paciente { get; init; }
    [Required] [StringLength(60)] public string? CirugiaRef { get; init; }
    [Required] public bool? ClasificacionVigente { get; init; }
    [Required] public bool? InsumosGestionados { get; init; }
    [Required] public bool? FamiliarResponsable { get; init; }
    [StringLength(500)] public string? Motivos { get; init; }
}
