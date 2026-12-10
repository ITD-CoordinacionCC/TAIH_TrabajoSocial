-- ====================================================================
--  00-rh-esquema.sql  ·  Persona 3: Recursos Humanos
--  CORRER SOLO EN LA PRIMARIA, antes de 01 y 02. Idempotente.
--  Agrega especialidad y cédula profesional al expediente del empleado
--  (las consume Quirófano, QX-05). La publicación replica el DDL, así que
--  las columnas llegan solas a la réplica: espera unos segundos antes de
--  correr 01-rh-lecturas.sql en la réplica.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
IF COL_LENGTH('dbo.rh_empleado', 'especialidad') IS NULL
    ALTER TABLE dbo.rh_empleado ADD especialidad VARCHAR(100) NULL;
GO
IF COL_LENGTH('dbo.rh_empleado', 'cedula_profesional') IS NULL
    ALTER TABLE dbo.rh_empleado ADD cedula_profesional VARCHAR(30) NULL;
GO
PRINT 'Esquema de Recursos Humanos actualizado.';
GO
