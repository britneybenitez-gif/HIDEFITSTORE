-- ========================================================================
-- HIDEFIT - EVIDENCIA VERIFICABLE DE 4 PAQUETES CRUD
-- Segunda entrega | Bases de Datos II | Oracle 18c+
-- Paquetes: PKG_CATEGORIA, PKG_PROVEEDOR, PKG_PRODUCTO, PKG_VARIANTE
--
-- EJECUTAR EN SQL DEVELOPER CON F5, CONECTADO COMO HIDEFIT.
-- No vuelve a crear paquetes ni tablas. Usa datos temporales de prueba.
-- Cada operacion se verifica consultando la tabla correspondiente.
-- ROLLBACK TO SAVEPOINT revierte inserciones, cambios y eliminaciones.
-- Las secuencias pueden avanzar: NEXTVAL no se revierte con ROLLBACK.
-- Si falla una comprobacion, se informa el error y se propaga a Oracle.
-- ========================================================================
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT === PREVALIDACION: PAQUETES CRUD INSTALADOS ===
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('PKG_CATEGORIA','PKG_PROVEEDOR','PKG_PRODUCTO','PKG_VARIANTE')
  AND object_type IN ('PACKAGE','PACKAGE BODY')
ORDER BY object_name, object_type;

PROMPT === PRUEBA DE LAS 16 OPERACIONES CRUD ===
DECLARE
    v_categoria NUMBER;
    v_proveedor NUMBER;
    v_producto  NUMBER;
    v_variante  NUMBER;
    v_cursor    SYS_REFCURSOR;
    v_cat       categoria%ROWTYPE;
    v_prov      proveedor%ROWTYPE;
    v_prod      producto%ROWTYPE;
    v_var       variante_producto%ROWTYPE;
    v_cuenta    NUMBER;
    v_nombre    VARCHAR2(150);
    v_precio    NUMBER;
    v_talla     VARCHAR2(30);
    v_sufijo    VARCHAR2(12) := SUBSTR(RAWTOHEX(SYS_GUID()), 1, 12);
    v_exitos    PLS_INTEGER := 0;

    PROCEDURE verificar(p_condicion BOOLEAN, p_mensaje VARCHAR2) IS
    BEGIN
        IF p_condicion IS NULL OR NOT p_condicion THEN
            RAISE_APPLICATION_ERROR(-20500, p_mensaje);
        END IF;
    END verificar;

    PROCEDURE registrar(p_descripcion VARCHAR2) IS
    BEGIN
        v_exitos := v_exitos + 1;
        DBMS_OUTPUT.PUT_LINE('OK ' || LPAD(v_exitos, 2, '0') ||
                             ' - ' || p_descripcion);
    END registrar;
BEGIN
    SAVEPOINT sp_crud_evidencia;
    DBMS_OUTPUT.PUT_LINE('=== INICIO: PRUEBAS CRUD DE HIDEFIT ===');

    -- PKG_CATEGORIA: crear / consultar / actualizar
    PKG_CATEGORIA.CREAR('QA_CAT_' || v_sufijo, 'Categoria temporal', v_categoria);
    SELECT COUNT(*) INTO v_cuenta FROM categoria WHERE id_categoria = v_categoria;
    verificar(v_cuenta = 1, 'CATEGORIA CREAR no guardo el registro');
    registrar('PKG_CATEGORIA - CREAR (ID=' || v_categoria || ')');

    PKG_CATEGORIA.CONSULTAR(v_categoria, v_cursor);
    FETCH v_cursor INTO v_cat;
    verificar(v_cursor%FOUND, 'CATEGORIA CONSULTAR no devolvio registro');
    CLOSE v_cursor;
    verificar(v_cat.id_categoria = v_categoria, 'CATEGORIA CONSULTAR devolvio otro ID');
    registrar('PKG_CATEGORIA - CONSULTAR');

    PKG_CATEGORIA.ACTUALIZAR(v_categoria, 'QA_MOD_' || v_sufijo, 'Categoria modificada');
    SELECT nombre_categoria INTO v_nombre FROM categoria WHERE id_categoria = v_categoria;
    verificar(v_nombre = 'QA_MOD_' || v_sufijo, 'CATEGORIA ACTUALIZAR no cambio el nombre');
    registrar('PKG_CATEGORIA - ACTUALIZAR');

    -- PKG_PROVEEDOR: crear / consultar / actualizar
    PKG_PROVEEDOR.CREAR('QA-NIT-' || v_sufijo, 'Proveedor temporal',
        'qa@hidefit.test', '3000000000', 'Direccion de prueba', v_proveedor);
    SELECT COUNT(*) INTO v_cuenta FROM proveedor WHERE id_proveedor = v_proveedor;
    verificar(v_cuenta = 1, 'PROVEEDOR CREAR no guardo el registro');
    registrar('PKG_PROVEEDOR - CREAR (ID=' || v_proveedor || ')');

    PKG_PROVEEDOR.CONSULTAR(v_proveedor, v_cursor);
    FETCH v_cursor INTO v_prov;
    verificar(v_cursor%FOUND, 'PROVEEDOR CONSULTAR no devolvio registro');
    CLOSE v_cursor;
    verificar(v_prov.id_proveedor = v_proveedor, 'PROVEEDOR CONSULTAR devolvio otro ID');
    registrar('PKG_PROVEEDOR - CONSULTAR');

    PKG_PROVEEDOR.ACTUALIZAR(v_proveedor, 'Proveedor actualizado',
        'qa.actualizado@hidefit.test', '3000000001', 'Direccion actualizada');
    SELECT nombre INTO v_nombre FROM proveedor WHERE id_proveedor = v_proveedor;
    verificar(v_nombre = 'Proveedor actualizado', 'PROVEEDOR ACTUALIZAR no cambio el nombre');
    registrar('PKG_PROVEEDOR - ACTUALIZAR');

    -- PKG_PRODUCTO: crear / consultar / actualizar (depende de CATEGORIA)
    PKG_PRODUCTO.CREAR('QA-PROD-' || v_sufijo, 'Producto temporal',
        v_categoria, 'Marca Prueba', 25000, 'Descripcion temporal', v_producto);
    SELECT COUNT(*) INTO v_cuenta FROM producto WHERE id_producto = v_producto;
    verificar(v_cuenta = 1, 'PRODUCTO CREAR no guardo el registro');
    registrar('PKG_PRODUCTO - CREAR (ID=' || v_producto || ')');

    PKG_PRODUCTO.CONSULTAR(v_producto, v_cursor);
    FETCH v_cursor INTO v_prod;
    verificar(v_cursor%FOUND, 'PRODUCTO CONSULTAR no devolvio registro');
    CLOSE v_cursor;
    verificar(v_prod.id_producto = v_producto, 'PRODUCTO CONSULTAR devolvio otro ID');
    registrar('PKG_PRODUCTO - CONSULTAR');

    PKG_PRODUCTO.ACTUALIZAR(v_producto, 'Producto actualizado',
        v_categoria, 'Marca Prueba', 29000, 'Descripcion actualizada');
    SELECT nombre, precio_base INTO v_nombre, v_precio FROM producto
    WHERE id_producto = v_producto;
    verificar(v_nombre = 'Producto actualizado' AND v_precio = 29000,
        'PRODUCTO ACTUALIZAR no cambio nombre/precio');
    registrar('PKG_PRODUCTO - ACTUALIZAR');

    -- PKG_VARIANTE: crear / consultar / actualizar (depende de PRODUCTO)
    PKG_VARIANTE.CREAR(v_producto, 'QA-SKU-' || v_sufijo,
        'M', 'NEGRO', 30000, 5, v_variante);
    SELECT COUNT(*) INTO v_cuenta FROM variante_producto WHERE id_variante = v_variante;
    verificar(v_cuenta = 1, 'VARIANTE CREAR no guardo el registro');
    registrar('PKG_VARIANTE - CREAR (ID=' || v_variante || ')');

    PKG_VARIANTE.CONSULTAR(v_variante, v_cursor);
    FETCH v_cursor INTO v_var;
    verificar(v_cursor%FOUND, 'VARIANTE CONSULTAR no devolvio registro');
    CLOSE v_cursor;
    verificar(v_var.id_variante = v_variante, 'VARIANTE CONSULTAR devolvio otro ID');
    registrar('PKG_VARIANTE - CONSULTAR');

    PKG_VARIANTE.ACTUALIZAR(v_variante, 'L', 'AZUL', 35000, 4);
    SELECT talla, precio INTO v_talla, v_precio FROM variante_producto
    WHERE id_variante = v_variante;
    verificar(v_talla = 'L' AND v_precio = 35000,
        'VARIANTE ACTUALIZAR no cambio talla/precio');
    registrar('PKG_VARIANTE - ACTUALIZAR');

    -- ELIMINAR EN ORDEN INVERSO (RESPETAR LLAVES FORANEAS)
    PKG_VARIANTE.ELIMINAR(v_variante);
    SELECT COUNT(*) INTO v_cuenta FROM variante_producto WHERE id_variante = v_variante;
    verificar(v_cuenta = 0, 'VARIANTE ELIMINAR no borro el registro');
    registrar('PKG_VARIANTE - ELIMINAR');

    PKG_PRODUCTO.ELIMINAR(v_producto);
    SELECT COUNT(*) INTO v_cuenta FROM producto WHERE id_producto = v_producto;
    verificar(v_cuenta = 0, 'PRODUCTO ELIMINAR no borro el registro');
    registrar('PKG_PRODUCTO - ELIMINAR');

    PKG_PROVEEDOR.ELIMINAR(v_proveedor);
    SELECT COUNT(*) INTO v_cuenta FROM proveedor WHERE id_proveedor = v_proveedor;
    verificar(v_cuenta = 0, 'PROVEEDOR ELIMINAR no borro el registro');
    registrar('PKG_PROVEEDOR - ELIMINAR');

    PKG_CATEGORIA.ELIMINAR(v_categoria);
    SELECT COUNT(*) INTO v_cuenta FROM categoria WHERE id_categoria = v_categoria;
    verificar(v_cuenta = 0, 'CATEGORIA ELIMINAR no borro el registro');
    registrar('PKG_CATEGORIA - ELIMINAR');

    verificar(v_exitos = 16, 'No se ejecutaron las 16 operaciones');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('RESULTADO: 16/16 OPERACIONES CRUD VERIFICADAS');
    ROLLBACK TO sp_crud_evidencia;
    DBMS_OUTPUT.PUT_LINE('SEGURIDAD: ROLLBACK APLICADO (SECUENCIAS PUEDEN AVANZAR)');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('FALLO EN PRUEBA CRUD: ' || SQLERRM);
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        ROLLBACK TO sp_crud_evidencia;
        DBMS_OUTPUT.PUT_LINE('ROLLBACK APLICADO DESPUES DEL ERROR');
        RAISE;
END;
/
