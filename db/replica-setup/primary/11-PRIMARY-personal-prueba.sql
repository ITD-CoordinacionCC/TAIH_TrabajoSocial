-- ====================================================================
--  11-PRIMARY-personal-prueba.sql  ·  CORRER EN LA PRIMARIA (1433)
--  Personal de prueba que Piso necesita consultar por rol (Enfermería / Médico).
--  UUID natural (DEFAULT NEWID()). Idempotente por nombre.
--  Las tablas rh_* se replican solas a la réplica; get_personal_x_* ya están allá.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- Puestos para Enfermería y Médico (ligados a su rol), por si no existen.
IF NOT EXISTS (SELECT 1 FROM dbo.rh_puesto WHERE nombre = 'Enfermera General')
    INSERT INTO dbo.rh_puesto (nombre, id_rol)
    VALUES ('Enfermera General', (SELECT id_rol FROM dbo.rh_rol WHERE nombre = 'Enfermería'));
GO
IF NOT EXISTS (SELECT 1 FROM dbo.rh_puesto WHERE nombre = 'Médico General')
    INSERT INTO dbo.rh_puesto (nombre, id_rol)
    VALUES ('Médico General', (SELECT id_rol FROM dbo.rh_rol WHERE nombre = 'Médico'));
GO

-- Enfermeras de prueba (para GET /api/personal?rol=ENFERMERIA)
IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE nombre = 'Ana Ruiz Soto')
    INSERT INTO dbo.rh_empleado (nombre, id_puesto, id_area, tipo_contrato, fecha_ingreso)
    VALUES ('Ana Ruiz Soto',
            (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre = 'Enfermera General'),
            (SELECT TOP 1 id_area FROM dbo.rh_area ORDER BY id_area), 'Base', '2025-06-01');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE nombre = 'Marta López Díaz')
    INSERT INTO dbo.rh_empleado (nombre, id_puesto, id_area, tipo_contrato, fecha_ingreso)
    VALUES ('Marta López Díaz',
            (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre = 'Enfermera General'),
            (SELECT TOP 1 id_area FROM dbo.rh_area ORDER BY id_area), 'Base', '2024-11-20');
GO

-- Médico de prueba (trae especialidad y cédula, para QX-05 / Expediente)
IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE nombre = 'Dr. Luis Parra Gil')
    INSERT INTO dbo.rh_empleado (nombre, id_puesto, id_area, tipo_contrato, fecha_ingreso, especialidad, cedula_profesional)
    VALUES ('Dr. Luis Parra Gil',
            (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre = 'Médico General'),
            (SELECT TOP 1 id_area FROM dbo.rh_area ORDER BY id_area), 'Base', '2024-03-10',
            'Cirugía General', 'CED-1234567');
GO

PRINT 'Personal de prueba sembrado (2 enfermeras, 1 médico).';
GO

-- Para ver los uuid que les tocaron (repartir a Expediente / Piso cuando se conecten):
--   SELECT e.uuid, e.nombre, r.nombre AS rol
--   FROM dbo.rh_empleado e
--   JOIN dbo.rh_puesto p ON e.id_puesto = p.id_puesto
--   JOIN dbo.rh_rol    r ON p.id_rol    = r.id_rol
--   WHERE e.nombre IN ('Ana Ruiz Soto','Marta López Díaz','Dr. Luis Parra Gil');
GO
