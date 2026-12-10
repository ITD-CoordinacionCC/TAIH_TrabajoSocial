-- CU-47
CREATE OR ALTER PROCEDURE dbo.get_ts_formato_piso @uuid uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;
    SELECT uuid AS Uuid, id_paciente_madre AS PacienteMadre, id_paciente_bebe AS PacienteBebe,
           solicitado_por AS SolicitadoPor, quien_recibe AS QuienRecibe, estado AS Estado,
           firmado AS Firmado, autorizado AS Autorizado, fecha_generacion AS Fecha
    FROM dbo.ts_formato_egreso_rn
    WHERE uuid = @uuid AND firmado = 1 AND autorizado = 1;
END;
GO
