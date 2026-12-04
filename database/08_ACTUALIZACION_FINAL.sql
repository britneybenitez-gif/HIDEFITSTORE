-- HIDEFIT / ampliacion no destructiva para entrega final.
-- Ejecutar F5 como HIDEFIT en XEPDB1, con la BD original ya instalada.
-- No elimina tablas ni carga datos. DDL Oracle confirma implicitamente; usar sesion sin DML pendiente.
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
DECLARE
 n NUMBER;
BEGIN
 IF USER <> 'HIDEFIT' THEN RAISE_APPLICATION_ERROR(-20510,'Ejecute como propietario HIDEFIT, no SYSTEM'); END IF;
 SELECT COUNT(*) INTO n FROM user_tables WHERE table_name IN ('USUARIO','CLIENTE','EMPLEADO','VENDEDOR','ADMINISTRADOR','CATEGORIA','PRODUCTO','ADMINISTRADOR_PRODUCTO','VARIANTE_PRODUCTO','PROVEEDOR','SUMINISTRO','COMPRA','DETALLE_COMPRA','VENTA','DETALLE_VENTA','PAGO','MOVIMIENTO_INVENTARIO','ALERTA_REABASTECIMIENTO');
 IF n <> 18 THEN RAISE_APPLICATION_ERROR(-20511,'Faltan tablas del esquema original; revise instalacion'); END IF;
 SELECT COUNT(*) INTO n FROM user_objects WHERE status='VALID' AND object_type IN ('PACKAGE','PACKAGE BODY') AND object_name IN ('PKG_VENTA','PKG_APP_CHECKOUT');
 IF n <> 4 THEN RAISE_APPLICATION_ERROR(-20512,'PKG_VENTA o PKG_APP_CHECKOUT no validos'); END IF;
END;
/
PROMPT === CUATRO FUNCIONES DE CONSULTA Y VALIDACION CON CURSORES ===
CREATE OR REPLACE FUNCTION fn_total_compras_cliente(p_cliente IN NUMBER)
RETURN NUMBER IS
 CURSOR c_compras IS SELECT total_venta FROM venta WHERE id_cliente=p_cliente
 AND estado IN ('PAGADO','ENVIADO','ENTREGADO');
 v_total NUMBER := 0;
BEGIN
 FOR r IN c_compras LOOP v_total := v_total + r.total_venta; END LOOP;
 RETURN v_total;
END;
/
CREATE OR REPLACE FUNCTION fn_total_compras_proveedor(p_proveedor IN NUMBER)
RETURN NUMBER IS
 CURSOR c_compras IS SELECT valor_total FROM compra WHERE id_proveedor=p_proveedor AND estado='APROBADA';
 v_total NUMBER := 0;
BEGIN
 FOR r IN c_compras LOOP v_total := v_total + r.valor_total; END LOOP;
 RETURN v_total;
END;
/
CREATE OR REPLACE FUNCTION fn_validar_stock_venta(p_venta IN NUMBER)
RETURN NUMBER IS
 CURSOR c_stock IS SELECT d.cantidad,v.stock_actual,v.estado,p.estado estado_producto
 FROM detalle_venta d JOIN variante_producto v ON v.id_variante=d.id_variante
 JOIN producto p ON p.id_producto=v.id_producto WHERE d.id_venta=p_venta;
 v_lineas NUMBER := 0;
BEGIN
 FOR r IN c_stock LOOP
  v_lineas := v_lineas + 1;
  IF r.cantidad > r.stock_actual OR r.estado <> 'ACTIVO' OR r.estado_producto <> 'ACTIVO' THEN RETURN 0; END IF;
 END LOOP;
 IF v_lineas=0 THEN RETURN 0; END IF;
 RETURN 1;
END;
/
CREATE OR REPLACE FUNCTION fn_total_pagado_venta(p_venta IN NUMBER)
RETURN NUMBER IS
 CURSOR c_pagos IS SELECT monto FROM pago WHERE id_venta=p_venta AND estado='APROBADO';
 v_total NUMBER := 0;
BEGIN
 FOR r IN c_pagos LOOP v_total := v_total + r.monto; END LOOP;
 RETURN v_total;
END;
/
PROMPT === PAQUETE DE CARRITO ATOMICO Y REPORTES (COMPATIBLE CON LA VERSION ANTERIOR DE JAVA) ===
CREATE OR REPLACE PACKAGE pkg_app_final AS
 PROCEDURE carrito_activo(p_cliente IN NUMBER,p_cursor OUT SYS_REFCURSOR);
 PROCEDURE agregar_carrito(p_cliente IN NUMBER,p_variante IN NUMBER,p_cantidad IN NUMBER);
 PROCEDURE reporte_categorias(p_cliente IN NUMBER,p_cursor OUT SYS_REFCURSOR);
 PROCEDURE reporte_productos(p_cliente IN NUMBER,p_cursor OUT SYS_REFCURSOR);
END pkg_app_final;
/
CREATE OR REPLACE PACKAGE BODY pkg_app_final AS
 PROCEDURE carrito_activo(p_cliente IN NUMBER,p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT * FROM vw_resumen_ventas WHERE id_venta=(
   SELECT MAX(id_venta) FROM venta WHERE id_cliente=p_cliente AND estado='EN_CARRITO' AND id_vendedor IS NULL);
 END;
 PROCEDURE agregar_carrito(p_cliente IN NUMBER,p_variante IN NUMBER,p_cantidad IN NUMBER) IS
  v_cliente NUMBER; v_venta NUMBER; v_estado VARCHAR2(12);
 BEGIN
  SAVEPOINT hf_app_final_carrito;
  SELECT id_usuario INTO v_cliente FROM cliente WHERE id_usuario=p_cliente FOR UPDATE;
  SELECT p.estado INTO v_estado FROM producto p JOIN variante_producto v ON v.id_producto=p.id_producto WHERE v.id_variante=p_variante;
  IF v_estado<>'ACTIVO' THEN RAISE_APPLICATION_ERROR(-20501,'Producto inactivo'); END IF;
  SELECT MAX(id_venta) INTO v_venta FROM venta WHERE id_cliente=p_cliente AND estado='EN_CARRITO' AND id_vendedor IS NULL;
  IF v_venta IS NULL THEN pkg_venta.crear(p_cliente,NULL,NULL,v_venta); END IF;
  pkg_app_checkout.agregar(v_venta,p_cliente,p_variante,p_cantidad);
  -- Sin COMMIT: Spring confirma la operacion completa.
 EXCEPTION WHEN NO_DATA_FOUND THEN
  ROLLBACK TO hf_app_final_carrito;
  RAISE_APPLICATION_ERROR(-20502,'Cliente o variante inexistente');
 WHEN OTHERS THEN
  ROLLBACK TO hf_app_final_carrito;
  RAISE;
 END;
 PROCEDURE reporte_categorias(p_cliente IN NUMBER,p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT c.nombre_categoria categoria,SUM(d.cantidad) unidades,SUM(d.subtotal) total
   FROM venta v JOIN detalle_venta d ON d.id_venta=v.id_venta
   JOIN variante_producto vp ON vp.id_variante=d.id_variante JOIN producto p ON p.id_producto=vp.id_producto
   JOIN categoria c ON c.id_categoria=p.id_categoria
   WHERE v.id_cliente=p_cliente AND v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
   GROUP BY c.id_categoria,c.nombre_categoria ORDER BY total DESC,c.nombre_categoria;
 END;
 PROCEDURE reporte_productos(p_cliente IN NUMBER,p_cursor OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN p_cursor FOR SELECT p.nombre producto,SUM(d.cantidad) unidades,SUM(d.subtotal) total
   FROM venta v JOIN detalle_venta d ON d.id_venta=v.id_venta
   JOIN variante_producto vp ON vp.id_variante=d.id_variante JOIN producto p ON p.id_producto=vp.id_producto
   WHERE v.id_cliente=p_cliente AND v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
   GROUP BY p.id_producto,p.nombre HAVING SUM(d.cantidad)>0 ORDER BY unidades DESC,p.nombre;
 END;
END pkg_app_final;
/
SELECT name,type,line,position,text FROM user_errors
 WHERE name IN ('FN_TOTAL_COMPRAS_CLIENTE','FN_TOTAL_COMPRAS_PROVEEDOR','FN_VALIDAR_STOCK_VENTA','FN_TOTAL_PAGADO_VENTA','PKG_APP_FINAL') AND attribute='ERROR' ORDER BY name,sequence;
DECLARE v_validos NUMBER;
BEGIN
 SELECT COUNT(*) INTO v_validos FROM user_objects WHERE status='VALID' AND
 ((object_type='FUNCTION' AND object_name IN ('FN_TOTAL_COMPRAS_CLIENTE','FN_TOTAL_COMPRAS_PROVEEDOR','FN_VALIDAR_STOCK_VENTA','FN_TOTAL_PAGADO_VENTA'))
 OR (object_name='PKG_APP_FINAL' AND object_type IN ('PACKAGE','PACKAGE BODY')));
 IF v_validos<>6 THEN RAISE_APPLICATION_ERROR(-20503,'Objetos finales invalidos o faltantes'); END IF;
 DBMS_OUTPUT.PUT_LINE('OK: seis objetos de actualizacion final validos (cuatro funciones y dos objetos del paquete)');
END;
/
WHENEVER SQLERROR CONTINUE NONE
