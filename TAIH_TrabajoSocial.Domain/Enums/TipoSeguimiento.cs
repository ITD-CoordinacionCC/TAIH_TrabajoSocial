using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

[System.Text.Json.Serialization.JsonConverter(typeof(System.Text.Json.Serialization.JsonStringEnumConverter<TipoSeguimiento>))]
public enum TipoSeguimiento { Estancia, PostEgreso }
