using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class OrientacionDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? DirigidoA { get; init; }
    public string? Tema { get; init; }
    public string? Contenido { get; init; }
    public string? MaterialEntregado { get; init; }
}
