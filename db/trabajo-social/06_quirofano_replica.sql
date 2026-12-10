-- CU-42. Autorizar EXECUTE únicamente a la aplicación con la política de Quirófano.
CREATE OR ALTER PROCEDURE dbo.get_ts_dictamen_quirofano
    @paciente int, @cirugia_ref varchar(60)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (1) uuid AS Uuid, id_paciente AS Paciente, cirugia_ref AS CirugiaRef,
           dictamen AS Dictamen, motivos AS Motivos, fecha AS Fecha
    FROM dbo.ts_validacion_prequirurgica
    WHERE id_paciente = @paciente AND cirugia_ref = @cirugia_ref
    ORDER BY fecha DESC, id_validacion DESC;
END;
GO
