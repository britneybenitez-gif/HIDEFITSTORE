-- HIDEFIT - VALIDAR ESTRUCTURA REAL Y RESTRICCIONES
-- Consultas exclusivamente de lectura. Util en la sustentacion.
SET DEFINE OFF;
PROMPT === TABLAS PROPIAS: ESPERADO 18 ===
SELECT COUNT(*) AS numero_tablas FROM user_tables;
SELECT table_name FROM user_tables ORDER BY table_name;
PROMPT === CANTIDAD DE RESTRICCIONES ===
SELECT constraint_type, COUNT(*) AS cantidad
FROM user_constraints
WHERE table_name IN (SELECT table_name FROM user_tables)
GROUP BY constraint_type ORDER BY constraint_type;
PROMPT === COLUMNAS CLAVE DE MODELO FISICO ===
SELECT table_name, column_name, data_type, data_precision, data_scale,
       nullable
FROM user_tab_columns
WHERE (table_name='PRODUCTO' AND column_name='ID_CATEGORIA')
   OR (table_name='VARIANTE_PRODUCTO' AND column_name='ID_PRODUCTO')
   OR (table_name='DETALLE_VENTA' AND column_name IN ('ID_VENTA','NUM_LINEA','ID_VARIANTE'))
   OR (table_name='DETALLE_COMPRA' AND column_name IN ('ID_COMPRA','NUM_LINEA','ID_VARIANTE'))
ORDER BY table_name, column_id;
PROMPT === INDICES EXPLICITOS Y JUSTIFICADOS ===
SELECT index_name,table_name FROM user_indexes WHERE index_name LIKE 'IX_%' ORDER BY index_name;
PROMPT === SECUENCIAS ===
SELECT sequence_name FROM user_sequences WHERE sequence_name LIKE 'SEQ_%' ORDER BY sequence_name;
PROMPT === TRIGGERS ===
SELECT trigger_name, table_name, status FROM user_triggers ORDER BY trigger_name;
PROMPT === VISTAS ===
SELECT view_name FROM user_views ORDER BY view_name;
PROMPT === OBJETOS INVALIDOS (ESPERADO: 0 FILAS) ===
SELECT object_name,object_type,status FROM user_objects WHERE status='INVALID'
ORDER BY object_type,object_name;
PROMPT === ERRORES COMPILACION (ESPERADO: 0 FILAS) ===
SELECT name,type,line,text FROM user_errors ORDER BY name,type,sequence;
