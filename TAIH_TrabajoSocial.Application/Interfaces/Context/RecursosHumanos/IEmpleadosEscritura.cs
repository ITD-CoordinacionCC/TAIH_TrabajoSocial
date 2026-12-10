using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Escrituras de empleados (primaria). Reciben el command como objeto de parámetros.
public interface IEmpleadosEscritura
{
    Task<RespuestaEntity?> Alta(AltaEmpleadoCommand empleado);
    Task<RespuestaEntity?> Actualizar(ActualizarEmpleadoCommand empleado);
    Task<RespuestaEntity?> Baja(BajaEmpleadoCommand baja);
    Task<RespuestaEntity?> RegistrarMovimiento(RegistrarMovimientoCommand movimiento);
}
