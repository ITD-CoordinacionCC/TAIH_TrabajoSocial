using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarAtencionDefuncionDto
{
    [Required] [StringLength(1000)] public string? Situacion { get; init; }
    [Required] [StringLength(500)] public string? Acompanamiento { get; init; }
    [StringLength(500)] public string? Acuerdos { get; init; }
}
