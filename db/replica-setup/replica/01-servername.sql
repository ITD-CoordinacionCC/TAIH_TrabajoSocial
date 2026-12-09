-- ====================================================================
--  01-servername.sql  (correr en la RÉPLICA)
--  Forzar @@SERVERNAME = 'sqlreplica'. Reiniciar el contenedor después
--  (docker restart taih-sqlreplica).
-- ====================================================================
IF @@SERVERNAME <> N'sqlreplica'
BEGIN
    DECLARE @old SYSNAME = CAST(SERVERPROPERTY('ServerName') AS SYSNAME);
    EXEC sp_dropserver @server = @old;
    EXEC sp_addserver  @server = N'sqlreplica', @local = N'LOCAL';
END
GO
SELECT @@SERVERNAME AS servername_actual;
GO
