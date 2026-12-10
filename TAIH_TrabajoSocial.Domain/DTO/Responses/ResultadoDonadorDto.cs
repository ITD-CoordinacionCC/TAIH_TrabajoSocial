using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ResultadoDonadorDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? Referencia { get; init; }
    public string? Resultado { get; init; }
}
