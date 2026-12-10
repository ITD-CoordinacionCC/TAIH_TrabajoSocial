using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarIdentificacionDto
{
    [Required] [StringLength(1000)] public string? Situacion { get; init; }
    [StringLength(500)] public string? Acuerdos { get; init; }
    [StringLength(200)] public string? IdentidadConfirmadaRef { get; init; }
}
