-- HIDEFIT - 02_PRUEBAS.sql
-- Ejecutar con F5 como HIDEFIT en XEPDB1 DESPUES de DDL.sql, DATOS.sql y las actualizaciones.
-- SOLO realiza consultas y llamadas de lectura; no elimina ni cambia datos.
-- Los SELECT estan aqui porque son pruebas para SQL Developer, NO en Java.
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT ==== 1. ESTADO DE OBJETOS Y ERRORES DE COMPILACION ====
SELECT object_type, status, COUNT(*) AS cantidad
FROM user_objects
WHERE object_type IN ('TABLE','FUNCTION','PACKAGE','PACKAGE BODY','TRIGGER','VIEW','SEQUENCE','INDEX')
GROUP BY object_type,status
ORDER BY object_type,status;

SELECT object_name,object_type,status
FROM user_objects WHERE status <> 'VALID'
ORDER BY object_type,object_name;

SELECT name,type,line,text
FROM user_errors ORDER BY name,type,sequence;

PROMPT ==== 2. VERIFICAR TABLAS Y DATOS DEMOSTRATIVOS ====
SELECT 'USUARIO' tabla, COUNT(*) total FROM usuario
UNION ALL SELECT 'CATEGORIA',COUNT(*) FROM categoria
UNION ALL SELECT 'PRODUCTO',COUNT(*) FROM producto
UNION ALL SELECT 'VARIANTE_PRODUCTO',COUNT(*) FROM variante_producto
UNION ALL SELECT 'PROVEEDOR',COUNT(*) FROM proveedor
UNION ALL SELECT 'COMPRA',COUNT(*) FROM compra
UNION ALL SELECT 'VENTA',COUNT(*) FROM venta
UNION ALL SELECT 'PAGO',COUNT(*) FROM pago;

PROMPT ==== 3. TRAZABILIDAD: COMPRAS, VENTAS E INVENTARIO ====
SELECT id_compra,estado,valor_total FROM compra ORDER BY id_compra;
SELECT id_venta,estado,total_venta FROM venta ORDER BY id_venta;
SELECT id_variante,sku,stock_actual,stock_minimo FROM variante_producto ORDER BY id_variante;
SELECT tipo,COUNT(*) AS movimientos,SUM(cantidad) AS unidades
FROM movimiento_inventario GROUP BY tipo ORDER BY tipo;

PROMPT ==== 4. PROBAR PROCEDIMIENTOS CON SYS_REFCURSOR ====
VARIABLE rc REFCURSOR
EXEC PKG_APP_CONSULTAS.CATALOGO(:rc)
PRINT rc
EXEC PKG_APP_CONSULTAS.INVENTARIO(:rc)
PRINT rc
EXEC PKG_APP_CONSULTAS.VENTAS(:rc)
PRINT rc
EXEC PKG_APP_CONSULTAS.TABLAS(:rc)
PRINT rc
EXEC PKG_APP_CONSULTAS.PROCEDIMIENTOS(:rc)
PRINT rc

PROMPT ==== 5. VERIFICAR PROPIEDAD Y PERMISOS, SIN MOSTRAR HASH DE CLAVES ====
BEGIN
  PKG_APP_SEGURIDAD.VERIFICAR_PROPIEDAD(301,1);
  PKG_APP_SEGURIDAD.VERIFICAR_VENDEDOR(301,3);
  DBMS_OUTPUT.PUT_LINE('OK: venta 301 del cliente 1 y atendida por vendedor 3');
END;
/

DECLARE
  v_id NUMBER;
BEGIN
  PKG_APP_SEGURIDAD.ID_USUARIO('ana@hidefit.test',v_id);
  DBMS_OUTPUT.PUT_LINE('OK: ID del cliente Ana = '||v_id);
  BEGIN
    PKG_APP_SEGURIDAD.VERIFICAR_PROPIEDAD(301,2);
    RAISE_APPLICATION_ERROR(-20998,'ERROR: se permitio acceder a una venta ajena');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20402 THEN
        DBMS_OUTPUT.PUT_LINE('OK: la seguridad rechazo la venta ajena (-20402)');
      ELSE
        RAISE;
      END IF;
  END;
END;
/

PROMPT ==== 6. INDICES, SECUENCIAS Y VISTAS ====
SELECT index_name,table_name FROM user_indexes WHERE index_name LIKE 'IX_%' ORDER BY index_name;
SELECT sequence_name FROM user_sequences WHERE sequence_name LIKE 'SEQ_%' ORDER BY sequence_name;
SELECT view_name FROM user_views WHERE view_name='VW_RESUMEN_VENTAS';

PROMPT ==== FIN DE PRUEBAS: REVISAR LA SALIDA Y USER_ERRORS ====
