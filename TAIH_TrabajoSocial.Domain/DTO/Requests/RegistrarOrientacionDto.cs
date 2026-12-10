using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarOrientacionDto
{
    [Required] [StringLength(50)] public string? DirigidoA { get; init; }
    [Required] [StringLength(120)] public string? Tema { get; init; }
    [Required] [StringLength(1000)] public string? Contenido { get; init; }
    [StringLength(200)] public string? MaterialEntregado { get; init; }
}
