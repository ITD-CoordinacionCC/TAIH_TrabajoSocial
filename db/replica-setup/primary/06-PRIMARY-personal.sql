-- ====================================================================
--  06-PRIMARY-personal.sql   ·  CORRER EN LA PRIMARIA (1433)
--  Agrega especialidad y cédula profesional al personal (para Quirófano).
--  Se replica solo a la réplica (DDL replication ON). Idempotente.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
IF COL_LENGTH('dbo.rh_empleado','especialidad') IS NULL
    ALTER TABLE dbo.rh_empleado ADD especialidad VARCHAR(100) NULL;
GO
IF COL_LENGTH('dbo.rh_empleado','cedula_profesional') IS NULL
    ALTER TABLE dbo.rh_empleado ADD cedula_profesional VARCHAR(30) NULL;
GO
-- Semilla para probar (al empleado demo le ponemos datos de médico).
UPDATE dbo.rh_empleado
SET especialidad = 'Cirugía general', cedula_profesional = '12345678'
WHERE nombre = 'Trabajador Social Demo' AND especialidad IS NULL;
GO
