-- ============================================================================
-- HIDEFIT / EVIDENCIAS DEL PUNTO G Y K: CUATRO TRIGGERS Y FORMATOS
-- Ejecutar conectado como HIDEFIT, despues de DDL.sql y DATOS.sql.
-- No contiene CREATE/DROP ni COMMIT. Requiere datos demo existentes.
-- Realiza UPDATE temporales y revierte al finalizar con SAVEPOINT.
-- Una prueba solo cuenta como aprobada si comprueba la regla especifica.
-- ============================================================================
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;
PROMPT === PRUEBAS DE TRIGGERS Y FORMATO DE DATOS ===

PROMPT === COMPROBAR QUE LOS TRIGGERS ESTEN HABILITADOS Y VALIDOS ===
SELECT t.trigger_name, t.table_name, t.status AS activacion,
       o.status AS compilacion
FROM user_triggers t
JOIN user_objects o ON o.object_name=t.trigger_name
                   AND o.object_type='TRIGGER'
WHERE t.trigger_name IN (
  'TRG_USUARIO_CORREO', 'TRG_PRODUCTO_DESCRIPCION',
  'TRG_VARIANTE_SKU', 'TRG_PAGO_VALIDAR'
)
ORDER BY t.trigger_name;

DECLARE
    v_usuario NUMBER;
    v_producto NUMBER;
    v_variante NUMBER;
    v_pago NUMBER;
    v_descripcion producto.descripcion%TYPE;
    v_exitos PLS_INTEGER := 0;

    PROCEDURE comprobar_error(p_codigo VARCHAR2, p_caso VARCHAR2) IS
        v_errores VARCHAR2(4000) := DBMS_UTILITY.FORMAT_ERROR_STACK;
    BEGIN
        IF INSTR(v_errores, p_codigo) > 0 THEN
            v_exitos := v_exitos + 1;
            DBMS_OUTPUT.PUT_LINE('OK ' || v_exitos || ' - ' || p_caso ||
                                 ' (se detecto ' || p_codigo || ')');
        ELSE
            RAISE_APPLICATION_ERROR(-20560,
                'Error inesperado en ' || p_caso || ': ' || SUBSTR(v_errores,1,1500));
        END IF;
    END;
BEGIN
    SAVEPOINT sp_triggers_hidefit;

    -- Comprobacion previa para no dar por buenas pruebas sin registros.
    SELECT MIN(id_usuario) INTO v_usuario FROM usuario;
    SELECT MIN(id_producto) INTO v_producto FROM producto;
    SELECT MIN(id_variante) INTO v_variante FROM variante_producto;
    SELECT MIN(id_pago) INTO v_pago FROM pago;

    IF v_usuario IS NULL OR v_producto IS NULL OR
       v_variante IS NULL OR v_pago IS NULL THEN
        RAISE_APPLICATION_ERROR(-20561,
            'Faltan registros de USUARIO, PRODUCTO, VARIANTE_PRODUCTO o PAGO');
    END IF;

    -- PRUEBA G02: El correo debe tener un formato basico correcto.
    BEGIN
        UPDATE usuario SET correo='correo_invalido'
        WHERE id_usuario=v_usuario;
        RAISE_APPLICATION_ERROR(-20562,
            'FALLO: se acepto un correo sin formato valido');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE=-20562 THEN RAISE; END IF;
            comprobar_error('ORA-20011','TRG_USUARIO_CORREO');
    END;

    -- PRUEBA G03: Descripcion en blanco se reemplaza automaticamente.
    UPDATE producto SET descripcion=' ' WHERE id_producto=v_producto;
    SELECT descripcion INTO v_descripcion FROM producto
    WHERE id_producto=v_producto;
    IF v_descripcion <> 'Sin descripcion registrada' OR v_descripcion IS NULL THEN
        RAISE_APPLICATION_ERROR(-20563,
            'FALLO: no se establecio la descripcion predeterminada');
    END IF;
    v_exitos := v_exitos + 1;
    DBMS_OUTPUT.PUT_LINE('OK ' || v_exitos ||
                         ' - TRG_PRODUCTO_DESCRIPCION: Sin descripcion registrada');

    -- PRUEBA G04: SKU requiere un minimo de 4 caracteres.
    BEGIN
        UPDATE variante_producto SET sku='AB'
        WHERE id_variante=v_variante;
        RAISE_APPLICATION_ERROR(-20564,
            'FALLO: se acepto un SKU de dos caracteres');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE=-20564 THEN RAISE; END IF;
            comprobar_error('ORA-20012','TRG_VARIANTE_SKU');
    END;

    -- PRUEBA G05/K: El importe no puede ser negativo.
    BEGIN
        UPDATE pago SET monto=-1000 WHERE id_pago=v_pago;
        RAISE_APPLICATION_ERROR(-20565,
            'FALLO: se acepto un importe negativo');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE=-20565 THEN RAISE; END IF;
            comprobar_error('ORA-20015','TRG_PAGO_VALIDAR');
    END;

    IF v_exitos <> 4 THEN
        RAISE_APPLICATION_ERROR(-20566,'No se verificaron las cuatro reglas');
    END IF;

    DBMS_OUTPUT.PUT_LINE('==========================================');
    DBMS_OUTPUT.PUT_LINE('RESULTADO: 4/4 TRIGGERS VERIFICADOS');
    ROLLBACK TO sp_triggers_hidefit;
    DBMS_OUTPUT.PUT_LINE('SEGURIDAD: MODIFICACIONES DE PRUEBA REVERTIDAS');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('FALLO EN PRUEBAS: '||SQLERRM);
        ROLLBACK TO sp_triggers_hidefit;
        DBMS_OUTPUT.PUT_LINE('ROLLBACK REALIZADO');
        RAISE;
END;
/
