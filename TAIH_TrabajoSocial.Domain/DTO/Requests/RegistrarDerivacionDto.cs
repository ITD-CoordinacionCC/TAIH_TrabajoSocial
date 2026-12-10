using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarDerivacionDto
{
    [Required] [StringLength(80)] public string? ModuloDestino { get; init; }
    [Required] [StringLength(500)] public string? Motivo { get; init; }
    [Required] public Prioridad? Prioridad { get; init; }
    [Required] public bool? DestinoIntegrado { get; init; }
}
