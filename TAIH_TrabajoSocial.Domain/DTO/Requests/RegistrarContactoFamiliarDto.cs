using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarContactoFamiliarDto
{
    [Required] [StringLength(40)] public string? Medio { get; init; }
    [Required] public DateTime? FechaAccion { get; init; }
    [Required] [StringLength(500)] public string? ResultadoContacto { get; init; }
    [StringLength(200)] public string? FamiliarResponsable { get; init; }
    [StringLength(250)] public string? DatosContacto { get; init; }
}
