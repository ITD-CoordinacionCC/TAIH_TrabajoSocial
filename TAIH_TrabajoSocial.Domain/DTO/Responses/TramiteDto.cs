using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class TramiteDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? Tipo { get; init; }
    public string? AreaResponsable { get; init; }
    public DateTime? FechaCompromiso { get; init; }
    public string? Estado { get; init; }
    public string? Avance { get; init; }
    public bool Vencido { get; init; }
}
