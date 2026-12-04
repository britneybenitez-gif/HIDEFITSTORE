-- F5: solo consultas, no modifica datos. Ejecutar antes de actualizar.
SET DEFINE OFF
PROMPT === CONEXION ACTUAL ===
SELECT USER AS esquema,SYS_CONTEXT('USERENV','CON_NAME') AS contenedor FROM dual;
PROMPT === TABLAS INSTALADAS ===
SELECT COUNT(*) AS tablas FROM user_tables;
SELECT table_name FROM user_tables ORDER BY table_name;
PROMPT === OBJETOS EXISTENTES ===
SELECT object_name,object_type,status FROM user_objects WHERE object_type IN ('PACKAGE','PACKAGE BODY','FUNCTION','TRIGGER') ORDER BY object_type,object_name;
PROMPT === ERRORES DE COMPILACION ===
SELECT name,type,line,text FROM user_errors WHERE attribute='ERROR' ORDER BY name,type,sequence;
