-- ====================================================================
--  10-PRIMARY-datos-prueba.sql   ·  CORRER EN LA PRIMARIA (1433)
--  Pacientes + derechohabiencia de prueba para Expediente/Consulta Externa.
--  Se replica solo a la réplica. Idempotente. (Requiere haber corrido el 08 antes,
--  por las columnas tipo / vigente_hasta / clinica_adscripcion.)
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- Paciente con derechohabiencia VIGENTE
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = 2001)
    INSERT INTO dbo.paciente_paciente (id_paciente, uuid_expediente, nombre, curp, fecha_nacimiento, sexo)
    VALUES (2001, '11111111-1111-4111-8111-111111111111', 'Paciente Vigente Demo', 'VIGE900101HDGRRS01', '1990-01-01', 'M');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_derechohabiencia WHERE id_paciente = 2001)
    INSERT INTO dbo.paciente_derechohabiencia
        (id_paciente, institucion, numero_afiliacion, estado, tipo, vigente_hasta, clinica_adscripcion)
    VALUES (2001, 'IMSS', '11111111111', 'Vigente', 'TITULAR', '2027-12-31', 'UMF 01');
GO

-- Paciente con derechohabiencia VENCIDA (NoVigente)
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = 2002)
    INSERT INTO dbo.paciente_paciente (id_paciente, uuid_expediente, nombre, curp, fecha_nacimiento, sexo)
    VALUES (2002, '22222222-2222-4222-8222-222222222222', 'Paciente Vencido Demo', 'VENC850505MDGRRS02', '1985-05-05', 'F');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_derechohabiencia WHERE id_paciente = 2002)
    INSERT INTO dbo.paciente_derechohabiencia
        (id_paciente, institucion, numero_afiliacion, estado, tipo, vigente_hasta, clinica_adscripcion)
    VALUES (2002, 'ISSSTE', '22222222222', 'NoVigente', 'BENEFICIARIO', '2024-01-01', 'Clinica Norte');
GO
