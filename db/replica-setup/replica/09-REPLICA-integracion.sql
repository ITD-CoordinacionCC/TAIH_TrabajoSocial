-- ====================================================================
--  09-REPLICA-integracion.sql   ·  CORRER EN LA REPLICA (1434)
--  SP de lectura de los endpoints expuestos. Dale unos segundos tras el 08.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- QX-06: identidad del paciente (consentimientos van vacíos, no son de TS)
CREATE OR ALTER PROCEDURE dbo.get_identidad_x_uuid
    @uuid UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.uuid_expediente AS PacienteUuid, p.nombre AS NombreCompleto, p.curp AS Curp
    FROM dbo.paciente_paciente p WHERE p.uuid_expediente = @uuid;
END
GO

-- Expediente: derechohabiencias por curp o número de afiliación (lista)
CREATE OR ALTER PROCEDURE dbo.get_derechohabiencias
    @curp VARCHAR(18) = NULL,
    @numero_afiliacion VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.numero_afiliacion AS NumeroAfiliacion,
           p.curp              AS Curp,
           d.tipo              AS Tipo,
           CAST(CASE WHEN d.estado = 'Vigente' THEN 1 ELSE 0 END AS BIT) AS Vigente,
           CONVERT(VARCHAR(10), d.vigente_hasta, 23) AS VigenteHasta,
           d.clinica_adscripcion AS ClinicaAdscripcion
    FROM dbo.paciente_derechohabiencia d
    INNER JOIN dbo.paciente_paciente p ON d.id_paciente = p.id_paciente
    WHERE (@curp IS NULL OR p.curp = @curp)
      AND (@numero_afiliacion IS NULL OR d.numero_afiliacion = @numero_afiliacion);
END
GO

-- Consulta Externa ENV-001: paciente + vigencia por curp
CREATE OR ALTER PROCEDURE dbo.get_paciente_externo_x_curp
    @curp VARCHAR(18)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1
        p.uuid_expediente AS Clave, p.curp AS Curp, p.nombre AS Nombre,
        CAST(NULL AS VARCHAR(100)) AS PrimerApellido,
        CAST(NULL AS VARCHAR(100)) AS SegundoApellido,
        CONVERT(VARCHAR(10), p.fecha_nacimiento, 23) AS FechaNacimiento,
        CASE p.sexo WHEN 'M' THEN 'HOMBRE' WHEN 'F' THEN 'MUJER' ELSE NULL END AS Sexo,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.paciente_derechohabiencia d
                 WHERE d.id_paciente = p.id_paciente AND d.estado='Vigente') THEN 1 ELSE 0 END AS BIT) AS Vigente,
        (SELECT CONVERT(VARCHAR(10), MAX(d.vigente_hasta),23) FROM dbo.paciente_derechohabiencia d
            WHERE d.id_paciente = p.id_paciente AND d.estado='Vigente') AS VigenteHasta
    FROM dbo.paciente_paciente p WHERE p.curp = @curp;
END
GO

-- Consulta Externa ENV-001: paciente + vigencia por clave (uuid)
CREATE OR ALTER PROCEDURE dbo.get_paciente_externo_x_clave
    @clave UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1
        p.uuid_expediente AS Clave, p.curp AS Curp, p.nombre AS Nombre,
        CAST(NULL AS VARCHAR(100)) AS PrimerApellido,
        CAST(NULL AS VARCHAR(100)) AS SegundoApellido,
        CONVERT(VARCHAR(10), p.fecha_nacimiento, 23) AS FechaNacimiento,
        CASE p.sexo WHEN 'M' THEN 'HOMBRE' WHEN 'F' THEN 'MUJER' ELSE NULL END AS Sexo,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.paciente_derechohabiencia d
                 WHERE d.id_paciente = p.id_paciente AND d.estado='Vigente') THEN 1 ELSE 0 END AS BIT) AS Vigente,
        (SELECT CONVERT(VARCHAR(10), MAX(d.vigente_hasta),23) FROM dbo.paciente_derechohabiencia d
            WHERE d.id_paciente = p.id_paciente AND d.estado='Vigente') AS VigenteHasta
    FROM dbo.paciente_paciente p WHERE p.uuid_expediente = @clave;
END
GO
