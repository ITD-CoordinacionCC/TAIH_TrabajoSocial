namespace TAIH_TrabajoSocial.Application;

public static class MensajesValidacion
{
    public const string NombreRequerido = "El nombre es obligatorio";
    public const string CurpInvalida = "La CURP no tiene un formato válido";
    public const string RolRequerido = "El rol es obligatorio";
    public const string TurnoRequerido = "El turno es obligatorio";
    public const string CantidadInvalida = "La cantidad de plazas debe ser mayor a cero";
    public const string RangoFechasInvalido = "La fecha final no puede ser anterior a la inicial";
    public const string TipoIncidenciaInvalido = "Tipo de incidencia no válido (Falta, Permiso, Vacaciones, Incapacidad)";
    public const string ResolucionIncidenciaInvalida = "Solo se puede Autorizar o Rechazar una incidencia";
    public const string TipoAsistenciaInvalido = "Tipo de registro no válido (Entrada, Salida)";
    public const string TipoEventoInvalido = "Tipo de aviso no válido (AltaProgramada, Defuncion, AltaVoluntaria, Abandono, Inasistencia)";
    public const string PacienteInvalido = "El identificador del paciente no es válido";
    public const string ModuloRequerido = "El módulo de origen es obligatorio";
    public const string DescripcionRequerida = "La descripción es obligatoria";
    public const string SinCambios = "No se indicó ningún cambio";
    public const string EmpleadoNoAutorizado = "No autorizado: el usuario no es personal activo del área";
}
