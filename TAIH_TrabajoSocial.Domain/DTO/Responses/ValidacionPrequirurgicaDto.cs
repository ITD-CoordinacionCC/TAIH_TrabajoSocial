using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ValidacionPrequirurgicaDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? CirugiaRef { get; init; }
    public string? Dictamen { get; init; }
    public string? Motivos { get; init; }
}
