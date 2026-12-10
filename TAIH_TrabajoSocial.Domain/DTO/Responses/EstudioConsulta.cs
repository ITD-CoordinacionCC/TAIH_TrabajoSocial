using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed record EstudioConsulta(Guid Uuid, Guid Caso, int Paciente, string? Nivel,
    string Estado, DateTime Fecha, decimal? IngresoFamiliar, int? Dependientes, string? Vivienda,
    string? Ocupacion, int? Puntaje, bool EsProvisional, DateTime? FechaVencimiento);
