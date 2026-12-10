using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarInformeSocialDto
{
    [Required] public string? Complemento { get; init; }
}
