-- ====================================================================
--  13-REPLICA-personal-rol.sql  ·  CORRER EN LA RÉPLICA (1434)
--  Lectura de personal por rol (Piso: GET /api/personal?rol=ENFERMERIA).
--  Lee de rh_empleado/rh_puesto/rh_rol, que ya están replicadas.
--  El match es insensible a mayúsculas y acentos (ENFERMERIA == Enfermería).
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.get_personal_x_rol
    @rol VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid    AS personal_uuid,
           e.nombre  AS nombre,
           r.nombre  AS rol
    FROM dbo.rh_empleado e WITH (NOLOCK)
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON e.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_rol    r  WITH (NOLOCK) ON pu.id_rol   = r.id_rol
    WHERE e.estado = 'Activo'
      AND (@rol IS NULL OR LTRIM(RTRIM(@rol)) = ''
           OR r.nombre COLLATE Latin1_General_CI_AI = @rol COLLATE Latin1_General_CI_AI)
    ORDER BY e.nombre;
END
GO

PRINT 'get_personal_x_rol desplegado en la réplica.';
GO
