namespace TAIH_TrabajoSocial.Application;

// Obtiene el token de servicio para llamar a otros módulos. Con el esquema RS256 de Seguridad
// el token lo emite Seguridad (client-credentials); si no hay config, devuelve "" (sin token).
public interface ITokenServicio
{
    string GenerarTokenServicio();
}
