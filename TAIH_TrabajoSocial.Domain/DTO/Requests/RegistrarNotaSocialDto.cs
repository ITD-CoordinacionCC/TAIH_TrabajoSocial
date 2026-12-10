using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarNotaSocialDto
{
    [Required] public int? Paciente { get; init; }
    [Required] public TipoNota? Tipo { get; init; }
    [Required] public string? Contenido { get; init; }
}
