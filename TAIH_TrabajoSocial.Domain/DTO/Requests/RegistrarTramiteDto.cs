using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarTramiteDto
{
    [Required] [StringLength(120)] public string? Tipo { get; init; }
    [Required] [StringLength(120)] public string? AreaResponsable { get; init; }
    [Required] public DateTime? FechaCompromiso { get; init; }
}
