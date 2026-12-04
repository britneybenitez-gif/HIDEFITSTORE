-- HIDEFIT - 00_CREAR_USUARIO.sql
-- Ejecutar con F5 como SYSTEM conectado a la PDB XEPDB1, NO como HIDEFIT.
-- Solo se utiliza la primera vez, cuando el usuario HIDEFIT NO existe.
-- Sustituir la contrasena de ejemplo por una privada y segura.

CREATE USER HIDEFIT
IDENTIFIED BY "CAMBIA_ESTA_CLAVE_PRIVADA_2026"
DEFAULT TABLESPACE USERS
QUOTA UNLIMITED ON USERS;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE,
      CREATE PROCEDURE,
      CREATE TRIGGER
TO HIDEFIT;

-- Verificar cuenta desde la conexion SYSTEM.
SELECT USERNAME, ACCOUNT_STATUS, DEFAULT_TABLESPACE
FROM DBA_USERS
WHERE USERNAME = 'HIDEFIT';

-- No conceder DBA para ejecutar la aplicacion.
-- Si el usuario HIDEFIT ya existe, NO volver a ejecutar CREATE USER.
