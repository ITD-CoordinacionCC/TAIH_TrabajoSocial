namespace TAIH_TrabajoSocial.Domain;

// CU-37 a CU-40: avisos que otros módulos envían a Trabajo Social.
public enum TipoEventoRecibido
{
    AltaProgramada,   // CU-37
    Defuncion,        // CU-38
    AltaVoluntaria,   // CU-39
    Abandono,         // CU-39
    Inasistencia      // CU-40
}
