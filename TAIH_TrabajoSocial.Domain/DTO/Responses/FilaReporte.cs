using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed record FilaReporte(string Grupo, string? Estado, int Total, double? MinutosPromedio);
