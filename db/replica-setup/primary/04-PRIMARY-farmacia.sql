-- ====================================================================
--  04-PRIMARY-farmacia.sql   ·  CORRER EN LA PRIMARIA (1433)
--  Agrega el UUID del paciente (el que genera Expediente, clave entre módulos).
--  DDL replication está en ON (default), así que la columna se replica sola
--  a la réplica. Idempotente.
-- ====================================================================
SET QUOTED_IDENTIFIER ON;   -- requerido para el índice filtrado de abajo
SET ANSI_NULLS ON;
GO
USE TAIH_TrabajoSocial;
GO

IF COL_LENGTH('dbo.paciente_paciente','uuid_expediente') IS NULL
    ALTER TABLE dbo.paciente_paciente ADD uuid_expediente UNIQUEIDENTIFIER NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_paciente_uuid_expediente')
    CREATE UNIQUE INDEX UX_paciente_uuid_expediente
    ON dbo.paciente_paciente(uuid_expediente) WHERE uuid_expediente IS NOT NULL;
GO

-- Semilla: paciente demo con el UUID del ejemplo de Farmacia (para que puedan probar ya).
UPDATE dbo.paciente_paciente
SET uuid_expediente = '3fa85f64-5717-4562-b3fc-2c963f66afa6'
WHERE id_paciente = 1001 AND uuid_expediente IS NULL;
GO
