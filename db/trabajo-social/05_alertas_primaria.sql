IF OBJECT_ID('dbo.ts_alerta_emitida') IS NULL
CREATE TABLE dbo.ts_alerta_emitida (
    tipo varchar(80) NOT NULL,
    recurso uniqueidentifier NOT NULL,
    vencimiento datetime2 NOT NULL,
    PRIMARY KEY (tipo, recurso, vencimiento)
);
GO

CREATE OR ALTER PROCEDURE dbo.post_ts_alertas_vencidas
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @ahora datetime2 = SYSUTCDATETIME(), @hoy date = CONVERT(date, SYSUTCDATETIME());
    DECLARE @nuevas table(tipo varchar(80), recurso uniqueidentifier, vencimiento datetime2);
    BEGIN TRANSACTION;
    ;WITH vencidas AS (
        SELECT 'TrabajoSocial.DonadoresVencidos' AS tipo, d.uuid AS recurso,
               CAST(d.fecha_limite AS datetime2) AS vencimiento
        FROM dbo.ts_gestion_donadores d
        WHERE d.fecha_limite < @hoy AND d.donadores_requeridos >
            (SELECT COUNT(*) FROM dbo.ts_resultado_donador r
             WHERE r.id_gestion_donadores = d.id_gestion_donadores AND r.resultado = 'Apto')
        UNION ALL
        SELECT 'Coordinacion.TramiteVencido', t.uuid, CAST(t.fecha_compromiso AS datetime2)
        FROM dbo.ts_tramite t WHERE t.estado = 'EnGestion' AND t.fecha_compromiso < @hoy
        UNION ALL
        SELECT 'TrabajoSocial.SeguimientoProgramado', s.uuid, s.proximo_contacto
        FROM dbo.ts_seguimiento s JOIN dbo.ts_caso_social c ON c.id_caso = s.id_caso
        WHERE s.proximo_contacto <= @ahora AND c.estado = 'Abierto'
        UNION ALL
        SELECT 'TrabajoSocial.SeguimientoCrisis', i.uuid, i.proximo_contacto
        FROM dbo.ts_intervencion_crisis i JOIN dbo.ts_caso_social c ON c.id_caso = i.id_caso
        WHERE i.proximo_contacto <= @ahora AND c.estado = 'Abierto'
    )
    INSERT dbo.ts_alerta_emitida(tipo, recurso, vencimiento)
    OUTPUT inserted.tipo, inserted.recurso, inserted.vencimiento INTO @nuevas
    SELECT TOP (100) v.tipo, v.recurso, v.vencimiento FROM vencidas v
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ts_alerta_emitida a WITH (UPDLOCK, HOLDLOCK)
                      WHERE a.tipo = v.tipo AND a.recurso = v.recurso AND a.vencimiento = v.vencimiento)
    ORDER BY v.vencimiento, v.recurso;

    INSERT dbo.ts_salida(tipo, datos)
    SELECT n.tipo, (SELECT n.recurso AS uuid, n.vencimiento AS vencimiento FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
    FROM @nuevas n;
    COMMIT;
END;
GO
