-- ====================================================================
--  02-distribution.sql  (correr en la PRIMARIA, después del reinicio)
--  Configura el Distribuidor LOCAL (la primaria es su propio distribuidor)
--  y registra al Publicador. Crea el folder de snapshot /var/opt/mssql/repldata.
--  Nota: crea la carpeta antes, dentro del contenedor:
--     docker exec taih-sqlprimary mkdir -p /var/opt/mssql/repldata
-- ====================================================================
USE master;
GO
-- 1) Distribuidor local
IF NOT EXISTS (SELECT 1 FROM sys.servers WHERE is_distributor = 1)
BEGIN
    EXEC sp_adddistributor @distributor = N'sqlprimary', @password = N'Dist_TAIH_2026!';
    EXEC sp_adddistributiondb @database = N'distribution', @security_mode = 1;
END
GO
-- 2) Registrar al publicador con su carpeta de snapshot
IF NOT EXISTS (SELECT 1 FROM msdb.dbo.MSdistpublishers WHERE name = N'sqlprimary')
BEGIN
    EXEC sp_adddistpublisher
         @publisher = N'sqlprimary',
         @distribution_db = N'distribution',
         @working_directory = N'/var/opt/mssql/repldata',
         @security_mode = 1;
END
GO
PRINT 'Distribuidor configurado.';
GO
