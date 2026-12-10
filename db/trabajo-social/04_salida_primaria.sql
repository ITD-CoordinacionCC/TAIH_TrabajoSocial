-- Despacho con arrendamiento y reintentos. El UUID del evento se conserva.
CREATE OR ALTER PROCEDURE dbo.patch_ts_tomar_salida
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH siguientes AS (
        SELECT TOP (5) * FROM dbo.ts_salida WITH (UPDLOCK, READPAST, READCOMMITTEDLOCK)
        WHERE entregado = 0 AND proximo_intento <= SYSUTCDATETIME()
        ORDER BY proximo_intento, id_salida
    )
    UPDATE siguientes SET arrendamiento = NEWID(), proximo_intento = DATEADD(minute, 5, SYSUTCDATETIME())
    OUTPUT inserted.uuid AS Uuid, inserted.tipo AS Tipo, inserted.datos AS Datos,
           inserted.arrendamiento AS Arrendamiento;
END;
GO

CREATE OR ALTER PROCEDURE dbo.patch_ts_confirmar_salida
    @uuid uniqueidentifier, @arrendamiento uniqueidentifier, @entregado bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @notas table(uuid uniqueidentifier NULL);
    UPDATE dbo.ts_salida
    SET entregado = @entregado, arrendamiento = NULL, proximo_intento = DATEADD(minute, 2, SYSUTCDATETIME())
    OUTPUT inserted.nota INTO @notas
    WHERE uuid = @uuid AND arrendamiento = @arrendamiento AND entregado = 0;
    IF @entregado = 1
        UPDATE n SET estado_sincronizacion = 'Sincronizada'
        FROM dbo.ts_nota_social n JOIN @notas e ON n.uuid = e.uuid;
    COMMIT;
END;
GO
