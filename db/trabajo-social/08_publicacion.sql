-- Ejecutar en la base publicada después de 01_esquema.sql y de crear TAIH_pub.
IF NOT EXISTS (SELECT 1 FROM dbo.sysarticles AS a
    JOIN dbo.syspublications AS p ON p.pubid = a.pubid
    WHERE p.name = N'TAIH_pub' AND a.name = N'ts_resultado_donador')
    EXEC sp_addarticle @publication = N'TAIH_pub', @article = N'ts_resultado_donador',
        @source_owner = N'dbo', @source_object = N'ts_resultado_donador',
        @destination_owner = N'dbo', @type = N'logbased';
GO

IF NOT EXISTS (SELECT 1 FROM dbo.sysarticles AS a
    JOIN dbo.syspublications AS p ON p.pubid = a.pubid
    WHERE p.name = N'TAIH_pub' AND a.name = N'ts_operacion')
    EXEC sp_addarticle @publication = N'TAIH_pub', @article = N'ts_operacion',
        @source_owner = N'dbo', @source_object = N'ts_operacion',
        @destination_owner = N'dbo', @type = N'logbased';
GO
