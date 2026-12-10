-- ====================================================================
--  07-REPLICA-personal.sql   ·  CORRER EN LA REPLICA (1434)
--  SP que consume Quirófano (QX-05): una persona del personal por UUID.
--  Dale unos segundos tras correr el 06 (que se repliquen las columnas).
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
CREATE OR ALTER PROCEDURE dbo.get_personal_x_uuid
    @uuid UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1
        e.uuid               AS PersonalUuid,
        e.nombre             AS NombreCompleto,
        pu.nombre            AS Puesto,
        e.especialidad       AS Especialidad,
        e.cedula_profesional AS CedulaProfesional,
        (SELECT TOP 1 t.nombre FROM dbo.rh_asignacion_turno a
         INNER JOIN dbo.rh_turno t ON a.id_turno = t.id_turno
         WHERE a.id_empleado = e.id_empleado ORDER BY a.fecha DESC) AS Turno,
        CAST(CASE WHEN e.estado = 'Activo' THEN 1 ELSE 0 END AS BIT) AS Activo
    FROM dbo.rh_empleado e
    INNER JOIN dbo.rh_puesto pu ON e.id_puesto = pu.id_puesto
    WHERE e.uuid = @uuid;
END
GO
