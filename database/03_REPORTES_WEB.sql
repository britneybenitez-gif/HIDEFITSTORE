-- Ejecutar como HIDEFIT (F5). No elimina ni modifica datos existentes.
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
BEGIN
 IF USER <> 'HIDEFIT' THEN RAISE_APPLICATION_ERROR(-20510,'Ejecute como propietario HIDEFIT'); END IF;
END;
/
CREATE OR REPLACE PACKAGE PKG_APP_REPORTES AS
 PROCEDURE POR_CATEGORIA(p_cliente IN NUMBER, p_dias IN NUMBER, p_cursor OUT SYS_REFCURSOR);
 PROCEDURE POR_PRODUCTO(p_cliente IN NUMBER, p_dias IN NUMBER, p_cursor OUT SYS_REFCURSOR);
 PROCEDURE POR_MES(p_cliente IN NUMBER, p_dias IN NUMBER, p_cursor OUT SYS_REFCURSOR);
 PROCEDURE PRODUCTOS_EDICION(p_cursor OUT SYS_REFCURSOR);
END PKG_APP_REPORTES;
/
CREATE OR REPLACE PACKAGE BODY PKG_APP_REPORTES AS
 PROCEDURE POR_CATEGORIA(p_cliente IN NUMBER, p_dias IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT c.nombre_categoria categoria, SUM(d.cantidad) unidades, SUM(d.subtotal) valor
   FROM venta v JOIN detalle_venta d ON d.id_venta=v.id_venta
   JOIN variante_producto vp ON vp.id_variante=d.id_variante JOIN producto p ON p.id_producto=vp.id_producto
   JOIN categoria c ON c.id_categoria=p.id_categoria
   WHERE (p_cliente IS NULL OR v.id_cliente=p_cliente) AND v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
     AND (p_dias=0 OR v.fecha_venta>=TRUNC(SYSDATE)-p_dias+1)
   GROUP BY c.nombre_categoria HAVING SUM(d.cantidad)>0 ORDER BY valor DESC;
 END;
 PROCEDURE POR_PRODUCTO(p_cliente IN NUMBER, p_dias IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT p.nombre producto, SUM(d.cantidad) unidades, SUM(d.subtotal) valor
   FROM venta v JOIN detalle_venta d ON d.id_venta=v.id_venta
   JOIN variante_producto vp ON vp.id_variante=d.id_variante JOIN producto p ON p.id_producto=vp.id_producto
   WHERE (p_cliente IS NULL OR v.id_cliente=p_cliente) AND v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
     AND (p_dias=0 OR v.fecha_venta>=TRUNC(SYSDATE)-p_dias+1)
   GROUP BY p.id_producto,p.nombre HAVING SUM(d.cantidad)>0 ORDER BY unidades DESC,valor DESC;
 END;
 PROCEDURE POR_MES(p_cliente IN NUMBER, p_dias IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT TO_CHAR(TRUNC(v.fecha_venta,'MM'),'YYYY-MM') periodo, COUNT(*) pedidos, SUM(v.total_venta) valor
   FROM venta v WHERE (p_cliente IS NULL OR v.id_cliente=p_cliente) AND v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
     AND (p_dias=0 OR v.fecha_venta>=TRUNC(SYSDATE)-p_dias+1)
   GROUP BY TRUNC(v.fecha_venta,'MM') ORDER BY TRUNC(v.fecha_venta,'MM');
 END;
 PROCEDURE PRODUCTOS_EDICION(p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT p.id_producto,p.codigo_producto,p.nombre,p.id_categoria,p.marca,p.precio_base,p.descripcion,p.estado,c.nombre_categoria
   FROM producto p JOIN categoria c ON c.id_categoria=p.id_categoria ORDER BY p.id_producto;
 END;
END PKG_APP_REPORTES;
/
SHOW ERRORS PACKAGE PKG_APP_REPORTES;
SHOW ERRORS PACKAGE BODY PKG_APP_REPORTES;

SELECT name,type,line,position,text FROM user_errors WHERE name='PKG_APP_REPORTES' AND attribute='ERROR' ORDER BY sequence;
DECLARE n NUMBER;
BEGIN
 SELECT COUNT(*) INTO n FROM user_objects WHERE object_name='PKG_APP_REPORTES' AND object_type IN ('PACKAGE','PACKAGE BODY') AND status='VALID';
 IF n<>2 THEN RAISE_APPLICATION_ERROR(-20504,'PKG_APP_REPORTES invalido'); END IF;
 DBMS_OUTPUT.PUT_LINE('OK: paquete de reportes web valido');
END;
/
WHENEVER SQLERROR CONTINUE NONE
