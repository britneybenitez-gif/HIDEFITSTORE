-- HIDEFIT - 5 REPORTES DE NEGOCIO EN BLOQUES ANONIMOS PL/SQL.
-- Copia de los reportes incluidos en DATOS.sql, separada para facilitar evidencias.
-- Ejecutar SOLO DESPUES de DDL.sql y DATOS.sql, como HIDEFIT.
-- Estos bloques solo consultan datos; no alteran informacion.
-- Los reportes tambien se ejecutan al correr DATOS.sql (F5).
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

-- 4. CINCO REPORTES PL/SQL CON CURSORES Y TIPOS COMPUESTOS
-- ====================================================================

-- 5 BLOQUES ANONIMOS DE REPORTES. Ejecutar F5 con SERVEROUTPUT ON.
-- Cubre 4 cursores explicitos (2 parametrizados), RECORD, TABLE, BULK COLLECT,
-- IF, CASE, WHILE, LOOP / EXIT y FOR ... IN (equivalente PL/SQL al FOR EACH).
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT ==== REPORTE 1: VENTAS PAGADAS POR PERIODO / CURSOR PARAMETRIZADO ====
DECLARE
 CURSOR c_ventas(p_inicio DATE,p_fin DATE) IS
  SELECT v.id_venta,v.fecha_venta,v.cliente,v.total_venta,v.unidades
  FROM vw_resumen_ventas v
  WHERE v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
    AND v.fecha_venta >= p_inicio AND v.fecha_venta < p_fin+1
  ORDER BY v.fecha_venta DESC,v.id_venta DESC;
 v_cuenta NUMBER:=0; v_total NUMBER:=0;
BEGIN
 FOR r IN c_ventas(TRUNC(SYSDATE)-30,TRUNC(SYSDATE)) LOOP
  DBMS_OUTPUT.PUT_LINE('Venta #'||r.id_venta||' | '||r.cliente||' | '||TO_CHAR(r.total_venta,'FM999G999G999D00','NLS_NUMERIC_CHARACTERS='',.''')||' COP');
  v_cuenta:=v_cuenta+1; v_total:=v_total+r.total_venta;
 END LOOP;
 IF v_cuenta=0 THEN DBMS_OUTPUT.PUT_LINE('Sin ventas pagadas en el periodo');
 ELSE DBMS_OUTPUT.PUT_LINE('Total de ventas: '||v_cuenta||' | COP: '||v_total); END IF;
END;
/

PROMPT ==== REPORTE 2: PRODUCTOS MAS VENDIDOS / JOIN GROUP BY HAVING ====
DECLARE
 CURSOR c_top IS
  SELECT p.nombre AS producto,vp.sku,SUM(d.cantidad) AS unidades,
         SUM(d.cantidad*d.precio_unitario) AS ingresos
  FROM detalle_venta d
  JOIN venta v ON v.id_venta=d.id_venta
  JOIN variante_producto vp ON vp.id_variante=d.id_variante
  JOIN producto p ON p.id_producto=vp.id_producto
  WHERE v.estado IN ('PAGADO','ENVIADO','ENTREGADO')
  GROUP BY p.nombre,vp.sku
  HAVING SUM(d.cantidad)>=1
  ORDER BY unidades DESC,ingresos DESC;
 v_pos NUMBER:=0;
BEGIN
 FOR r IN c_top LOOP
  v_pos:=v_pos+1;
  DBMS_OUTPUT.PUT_LINE(v_pos||'. '||r.producto||' ('||r.sku||') unidades='||r.unidades||' ingresos='||r.ingresos);
 END LOOP;
 IF v_pos=0 THEN DBMS_OUTPUT.PUT_LINE('No hay ventas pagadas'); END IF;
END;
/

PROMPT ==== REPORTE 3: COMPRAS POR PROVEEDOR / CURSOR PARAMETRIZADO ====
DECLARE
 CURSOR c_compras(p_proveedor NUMBER) IS
  SELECT c.id_compra,c.fecha_compra,c.estado,c.valor_total,p.nombre
  FROM compra c JOIN proveedor p ON p.id_proveedor=c.id_proveedor
  WHERE c.id_proveedor=p_proveedor
  ORDER BY c.fecha_compra DESC,c.valor_total DESC;
 v_suma NUMBER:=0; v_estado VARCHAR2(60);
BEGIN
 FOR r IN c_compras(1) LOOP
  v_estado:=CASE r.estado WHEN 'APROBADA' THEN 'RECIBIDA' WHEN 'BORRADOR' THEN 'EN PREPARACION' ELSE 'ANULADA' END;
  DBMS_OUTPUT.PUT_LINE(r.nombre||' | compra '||r.id_compra||' | '||v_estado||' | COP '||r.valor_total);
  IF r.estado='APROBADA' THEN v_suma:=v_suma+r.valor_total; END IF;
 END LOOP;
 DBMS_OUTPUT.PUT_LINE('Total de compras aprobadas de este proveedor: COP '||v_suma);
END;
/

PROMPT ==== REPORTE 4: STOCK BAJO / RECORD, TABLE, BULK COLLECT, WHILE ====
DECLARE
 TYPE t_variante IS RECORD (sku variante_producto.sku%TYPE, nombre_producto producto.nombre%TYPE,
  actual variante_producto.stock_actual%TYPE, minimo variante_producto.stock_minimo%TYPE);
 TYPE t_lista IS TABLE OF t_variante INDEX BY PLS_INTEGER;
 v_registros t_lista; v_i PLS_INTEGER:=1;
BEGIN
 SELECT v.sku,p.nombre,v.stock_actual,v.stock_minimo
 BULK COLLECT INTO v_registros
 FROM variante_producto v INNER JOIN producto p ON p.id_producto=v.id_producto
 WHERE v.stock_actual <= v.stock_minimo
 ORDER BY v.stock_actual,v.sku;
 WHILE v_i <= v_registros.COUNT LOOP
  DBMS_OUTPUT.PUT_LINE(v_registros(v_i).sku||' / '||v_registros(v_i).nombre_producto||
   ' => stock: '||v_registros(v_i).actual||' / minimo: '||v_registros(v_i).minimo);
  v_i:=v_i+1;
 END LOOP;
 IF v_registros.COUNT=0 THEN DBMS_OUTPUT.PUT_LINE('No se detectaron variantes con bajo stock'); END IF;
END;
/

PROMPT ==== REPORTE 5: RESUMEN DE PAGOS / CURSOR EXPLICITO Y LOOP/FETCH ====
DECLARE
 CURSOR c_pagos IS
  SELECT estado,COUNT(*) AS cantidad,NVL(SUM(monto),0) AS total
  FROM pago WHERE fecha_pago >= TRUNC(SYSDATE)-365
  GROUP BY estado ORDER BY total DESC,estado;
 v_r c_pagos%ROWTYPE;
 v_suma NUMBER:=0;
BEGIN
 OPEN c_pagos;
 LOOP
  FETCH c_pagos INTO v_r;
  EXIT WHEN c_pagos%NOTFOUND;
  DBMS_OUTPUT.PUT_LINE('Estado: '||v_r.estado||' / pagos='||v_r.cantidad||' / COP '||v_r.total);
  IF v_r.estado='APROBADO' THEN v_suma:=v_suma+v_r.total; END IF;
 END LOOP;
 CLOSE c_pagos;
 DBMS_OUTPUT.PUT_LINE('Total aprobado: COP '||v_suma);
EXCEPTION WHEN OTHERS THEN
 IF c_pagos%ISOPEN THEN CLOSE c_pagos; END IF;
 RAISE;
END;
/


-- ====================================================================
