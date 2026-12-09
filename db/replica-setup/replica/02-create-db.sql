-- ====================================================================
--  02-create-db.sql  (correr en la RÉPLICA)
--  La base destino debe existir antes de la suscripción. El snapshot
--  (sync_type='automatic') crea dentro las tablas y datos; NO se corre
--  init.sql aquí.
-- ====================================================================
IF DB_ID('TAIH_TrabajoSocial') IS NULL
    CREATE DATABASE TAIH_TrabajoSocial;
GO
PRINT 'Base TAIH_TrabajoSocial creada (vacia) en la replica, lista para el snapshot.';
GO
