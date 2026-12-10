namespace TAIH_TrabajoSocial.Domain;

// Personal filtrado por rol (Piso: GET /api/personal?rol=ENFERMERIA).
// Lo arma get_personal_x_rol a partir de rh_empleado -> rh_puesto -> rh_rol.
public class PersonalRolEntity
{
    public Guid PersonalUuid { get; set; }
    public string? Nombre { get; set; }
    public string? Rol { get; set; }
}
