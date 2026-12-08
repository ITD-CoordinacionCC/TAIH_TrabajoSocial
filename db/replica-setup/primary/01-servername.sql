-- ====================================================================
--  01-servername.sql  (correr en la PRIMARIA)
--  En contenedores Linux, @@SERVERNAME suele no coincidir con el hostname,
--  y la replicación lo exige. Lo forzamos a 'sqlprimary'.
--  IMPORTANTE: después de correr esto hay que REINICIAR el contenedor
--  (docker restart taih-sqlprimary) para que tome efecto.
-- ====================================================================
IF @@SERVERNAME <> N'sqlprimary'
BEGIN
    DECLARE @old SYSNAME = CAST(SERVERPROPERTY('ServerName') AS SYSNAME);
    EXEC sp_dropserver @server = @old;
    EXEC sp_addserver  @server = N'sqlprimary', @local = N'LOCAL';
END
GO
SELECT @@SERVERNAME AS servername_actual;
GO
