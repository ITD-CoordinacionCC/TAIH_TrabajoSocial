-- ====================================================================
--  16-PRIMARY-plan-egreso-equipo.sql   (correr en la PRIMARIA)
--  CU-18: guardar el folio de la solicitud de equipo de Almacén
--         dentro del plan de egreso del caso.
--
--  Nota de replicación: la publicación TAIH_pub tiene @replicate_ddl=1
--  (valor por defecto), así que este ALTER TABLE ADD COLUMN se replica
--  solo a la réplica. Después hay que redeplegar el read SP get_ts_plan_egreso
--  en la réplica (03_replica.sql) para que devuelva la nueva columna.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- 1) Columna nueva (idempotente: solo si no existe)
IF COL_LENGTH('dbo.ts_plan_egreso', 'folio_solicitud_equipo') IS NULL
    ALTER TABLE dbo.ts_plan_egreso ADD folio_solicitud_equipo varchar(100) NULL;
GO

-- 2) SP de escritura: enlaza el folio de Almacén al plan de egreso del caso.
--    Devuelve Codigo/Mensaje igual que los demás SP de escritura.
CREATE OR ALTER PROCEDURE dbo.post_ts_plan_egreso_equipo
    @caso uniqueidentifier,
    @folio_solicitud varchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id_caso int;
    SELECT @id_caso = id_caso FROM dbo.ts_caso_social WHERE uuid = @caso;

    IF @id_caso IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Caso no encontrado' AS Mensaje;
        RETURN;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.ts_plan_egreso WHERE id_caso = @id_caso)
    BEGIN
        SELECT '404' AS Codigo, N'No existe plan de egreso para el caso' AS Mensaje;
        RETURN;
    END;

    UPDATE dbo.ts_plan_egreso
       SET folio_solicitud_equipo = @folio_solicitud
     WHERE id_caso = @id_caso;

    SELECT '200' AS Codigo, N'Folio de equipo guardado en el plan de egreso' AS Mensaje;
END;
GO
