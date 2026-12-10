using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarGestionDonadoresDto
{
    [Required] public DateTime? FechaLimite { get; init; }
}
