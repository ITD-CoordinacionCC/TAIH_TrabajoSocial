using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarResultadoDonadorDto
{
    [Required] [StringLength(100)] public string? Referencia { get; init; }
    [Required] public ResultadoDonacion? Resultado { get; init; }
}
