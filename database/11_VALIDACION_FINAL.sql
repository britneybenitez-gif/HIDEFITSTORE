-- F5 como HIDEFIT, tras 03 y 08. Solo lectura.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SELECT object_type,status,COUNT(*) cantidad FROM user_objects WHERE object_type IN ('TABLE','FUNCTION','PACKAGE','PACKAGE BODY','TRIGGER','VIEW','SEQUENCE') GROUP BY object_type,status ORDER BY object_type,status;
SELECT object_name,object_type,status FROM user_objects WHERE status='INVALID' ORDER BY object_type,object_name;
SELECT name,type,line,position,text FROM user_errors WHERE attribute='ERROR' ORDER BY name,type,sequence;
DECLARE n NUMBER;
BEGIN
 SELECT COUNT(*) INTO n FROM user_objects WHERE status='VALID' AND object_type='FUNCTION' AND object_name IN ('FN_TOTAL_COMPRAS_CLIENTE','FN_TOTAL_COMPRAS_PROVEEDOR','FN_VALIDAR_STOCK_VENTA','FN_TOTAL_PAGADO_VENTA');
 IF n<>4 THEN RAISE_APPLICATION_ERROR(-20610,'No estan validas las cuatro funciones'); END IF;
 SELECT COUNT(*) INTO n FROM user_objects WHERE status='VALID' AND object_type IN ('PACKAGE','PACKAGE BODY') AND object_name IN ('PKG_APP_REPORTES','PKG_APP_FINAL');
 IF n<>4 THEN RAISE_APPLICATION_ERROR(-20611,'Paquetes nuevos invalidos o faltantes'); END IF;
 SELECT COUNT(*) INTO n FROM user_objects WHERE status='INVALID';
 IF n<>0 THEN RAISE_APPLICATION_ERROR(-20612,'Hay objetos invalidos: revise salida'); END IF;
 DBMS_OUTPUT.PUT_LINE('OK: cuatro funciones, dos paquetes nuevos y sin objetos invalidos');
END;
/
PROMPT === USUARIOS EXISTENTES (SIN CONTRASENAS NI HASH) ===
SELECT u.id_usuario,u.correo,u.estado,
CASE WHEN a.id_usuario IS NOT NULL THEN 'ADMINISTRADOR' WHEN v.id_usuario IS NOT NULL THEN 'VENDEDOR' WHEN c.id_usuario IS NOT NULL THEN 'CLIENTE' ELSE 'SIN ROL' END AS rol
FROM usuario u LEFT JOIN administrador a ON a.id_usuario=u.id_usuario LEFT JOIN vendedor v ON v.id_usuario=u.id_usuario LEFT JOIN cliente c ON c.id_usuario=u.id_usuario ORDER BY u.id_usuario;
WHENEVER SQLERROR CONTINUE NONE
