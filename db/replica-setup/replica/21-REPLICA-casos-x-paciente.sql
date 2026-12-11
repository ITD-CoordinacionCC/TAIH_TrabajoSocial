-- 21-REPLICA-casos-x-paciente.sql  ·  CORRER EN LA REPLICA (1434)
-- Enriquece "Buscar caso": ahora devuelve también datos del paciente
-- (nombre, CURP, fecha de nacimiento, sexo) y su derechohabiencia vigente.
-- Idempotente (CREATE OR ALTER). Solo lee tablas ya replicadas.
SET NOCOUNT ON;
GO

CREATE OR ALTER PROCEDURE dbo.get_casos_x_paciente
    @id_paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.uuid, c.id_paciente, c.episodio, c.estado, c.es_medico_legal,
           e.uuid AS responsable, c.fecha_apertura, c.fecha_cierre,
           p.nombre           AS paciente_nombre,
           p.curp             AS paciente_curp,
           p.fecha_nacimiento AS paciente_fecha_nacimiento,
           p.sexo             AS paciente_sexo,
           dh.institucion     AS derechohabiencia_institucion,
           dh.estado          AS derechohabiencia_estado
    FROM dbo.ts_caso_social c
    INNER JOIN dbo.paciente_paciente p WITH (NOLOCK) ON c.id_paciente = p.id_paciente
    LEFT  JOIN dbo.rh_empleado       e WITH (NOLOCK) ON c.id_empleado_responsable = e.id_empleado
    OUTER APPLY (SELECT TOP 1 institucion, estado
                 FROM dbo.paciente_derechohabiencia WITH (NOLOCK)
                 WHERE id_paciente = c.id_paciente
                 ORDER BY fecha_registro DESC) dh
    WHERE c.id_paciente = @id_paciente;
END
GO

-- Lista TODOS los casos (con datos de paciente) para elegir sin escribir el ID.
-- @estado opcional: 'Abierto' / 'Cerrado' (NULL = todos).
CREATE OR ALTER PROCEDURE dbo.get_casos
    @estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.uuid, c.id_paciente, c.episodio, c.estado, c.es_medico_legal,
           e.uuid AS responsable, c.fecha_apertura, c.fecha_cierre,
           p.nombre           AS paciente_nombre,
           p.curp             AS paciente_curp,
           p.fecha_nacimiento AS paciente_fecha_nacimiento,
           p.sexo             AS paciente_sexo,
           dh.institucion     AS derechohabiencia_institucion,
           dh.estado          AS derechohabiencia_estado
    FROM dbo.ts_caso_social c
    INNER JOIN dbo.paciente_paciente p WITH (NOLOCK) ON c.id_paciente = p.id_paciente
    LEFT  JOIN dbo.rh_empleado       e WITH (NOLOCK) ON c.id_empleado_responsable = e.id_empleado
    OUTER APPLY (SELECT TOP 1 institucion, estado
                 FROM dbo.paciente_derechohabiencia WITH (NOLOCK)
                 WHERE id_paciente = c.id_paciente
                 ORDER BY fecha_registro DESC) dh
    WHERE (@estado IS NULL OR c.estado = @estado)
    ORDER BY c.fecha_apertura DESC;
END
GO

PRINT 'get_casos_x_paciente y get_casos (datos de paciente) desplegados en la replica.';
GO
