namespace TAIH_TrabajoSocial.Application;

// Códigos que regresan los SP (estilo HTTP). Evita valores en duro en handlers y controllers.
public static class CodigoRespuesta
{
    public const string Ok = "200";
    public const string Creado = "201";
    public const string SolicitudInvalida = "400";
    public const string NoEncontrado = "404";
    public const string Conflicto = "409";
}
