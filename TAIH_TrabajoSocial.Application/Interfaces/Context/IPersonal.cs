using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IPersonal
{
    Task<PersonalDto?> GetPorUuid(Guid uuid);   // QX-05: validar personal
}
