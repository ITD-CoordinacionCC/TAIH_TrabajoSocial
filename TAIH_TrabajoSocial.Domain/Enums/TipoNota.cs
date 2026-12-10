using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

[System.Text.Json.Serialization.JsonConverter(typeof(System.Text.Json.Serialization.JsonStringEnumConverter<TipoNota>))]
public enum TipoNota { TrabajoSocial, EstudioSocioeconomico, Clasificacion, Informe, Cierre, ContactoFamiliar, EgresoRn }
