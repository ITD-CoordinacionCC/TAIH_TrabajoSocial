-- ====================================================================
--  04-subscription.sql  (correr en la PRIMARIA, cuando el snapshot ya terminó)
--  Crea la suscripción PUSH hacia la réplica. El agente de distribución
--  (en el distribuidor = primaria) aplica el snapshot y luego replica en
--  continuo hacia sqlreplica.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
-- 1) Suscripción push
EXEC sp_addsubscription
     @publication = N'TAIH_pub',
     @subscriber = N'sqlreplica',
     @destination_db = N'TAIH_TrabajoSocial',
     @subscription_type = N'push',
     @sync_type = N'automatic',          -- el snapshot crea esquema + datos en la réplica
     @article = N'all';
GO
-- 2) Agente de distribución (se conecta a la réplica con el login sa)
EXEC sp_addpushsubscription_agent
     @publication = N'TAIH_pub',
     @subscriber = N'sqlreplica',
     @subscriber_db = N'TAIH_TrabajoSocial',
     @subscriber_security_mode = 0,
     @subscriber_login = N'sa',
     @subscriber_password = N'Admin_TAIH_2026!';
GO
PRINT 'Suscripcion creada. En 1-2 min la replica tendra el esquema y los datos, y seguira en continuo.';
GO
