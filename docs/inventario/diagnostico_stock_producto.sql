-- =====================================================================
-- Diagnostico: ¿por que el stock de un producto no coincide entre pantallas?
-- (Ej.: Existencias dice 25 y al despachar sale "en stock -8, insuficiente".)
-- Cambiar el 20 por el ID_PRODUCTO a revisar. Ejecutar cada consulta por separado. Compatible con Oracle 11g. Solo lectura.
-- =====================================================================

-- 1) Filas de existencia del producto. NORMAL = 1 fila. Si salen 2 o mas, ahi esta el problema:
--    la pantalla Existencias SUMA todas las filas (25) y el detalle de la solicitud mostraba solo la primera (-8).
SELECT ID_SUMINISTRO_EXISTENCIA, ID_PRODUCTO, EXISTENCIA
FROM INV_SUMINISTRO_EXISTENCIA
WHERE ID_PRODUCTO = 20
ORDER BY ID_SUMINISTRO_EXISTENCIA;

-- 2) Todos los productos que tienen mas de una fila de existencia (para saber cuantos mas estan afectados)
SELECT e.ID_PRODUCTO, p.DESCRIPCION, COUNT(*) AS FILAS, SUM(e.EXISTENCIA) AS SUMA, MIN(e.EXISTENCIA) AS MENOR, MAX(e.EXISTENCIA) AS MAYOR
FROM INV_SUMINISTRO_EXISTENCIA e LEFT JOIN INV_PRODUCTO p ON p.ID_PRODUCTO = e.ID_PRODUCTO
GROUP BY e.ID_PRODUCTO, p.DESCRIPCION
HAVING COUNT(*) > 1
ORDER BY e.ID_PRODUCTO;

-- 3) Movimientos del producto, en orden, con saldo acumulado (ingresos cerrados, ajustes y egresos de cualquier estado)
SELECT TO_CHAR(FECHA, 'YYYY-MM-DD HH24:MI') AS FECHA, TIPO, DETALLE, ENTRA, SALE,
       SUM(ENTRA - SALE) OVER (ORDER BY FECHA, ORDEN) AS SALDO_ACUMULADO
FROM (
    SELECT NVL(c.FECHA_RECIBIDO, c.FECHA_COMPRA) AS FECHA, 1 AS ORDEN, 'INGRESO' AS TIPO,
           'Ingreso #' || c.ID_SUMINISTRO_INGRESO_CAB || ' factura ' || c.NUMERO_FACTURA AS DETALLE, d.CANTIDAD AS ENTRA, 0 AS SALE
    FROM INV_SUMINISTRO_INGRESO_DET d JOIN INV_SUMINISTRO_INGRESO_CAB c ON c.ID_SUMINISTRO_INGRESO_CAB = d.ID_SUMINISTRO_INGRESO_CAB
    WHERE d.ID_PRODUCTO = 20 AND c.ESTADO = 'C'
    UNION ALL
    SELECT a.FECHA, 2, 'AJUSTE', a.MOTIVO || ' (antes ' || a.EXISTENCIA_ANTERIOR || ', despues ' || a.EXISTENCIA_NUEVA || ')', a.CANTIDAD, 0
    FROM INV_SUMINISTRO_AJUSTE a WHERE a.ID_PRODUCTO = 20
    UNION ALL
    SELECT c.FECHA_SOLICITUD, 3, 'EGRESO ' || c.ESTADO_SOLICITUD, 'Solicitud #' || c.ID_SUMINISTRO_EGRESO_CAB, 0,
           CASE WHEN c.ESTADO_SOLICITUD = 'ENTREGADO' THEN d.CANTIDAD ELSE 0 END
    FROM INV_SUMINISTRO_EGRESO_DET d JOIN INV_SUMINISTRO_EGRESO_CAB c ON c.ID_SUMINISTRO_EGRESO_CAB = d.ID_SUMINISTRO_EGRESO_CAB
    WHERE d.ID_PRODUCTO = 20
)
ORDER BY FECHA, ORDEN;

-- 4) Conciliacion: lo que deberia haber segun los movimientos vs lo que dice la tabla de existencias
SELECT INGRESOS, AJUSTES, ENTREGADO, (INGRESOS + AJUSTES - ENTREGADO) AS ESPERADO, EXISTENCIA_TABLA,
       EXISTENCIA_TABLA - (INGRESOS + AJUSTES - ENTREGADO) AS DIFERENCIA
FROM (
    SELECT (SELECT NVL(SUM(d.CANTIDAD), 0) FROM INV_SUMINISTRO_INGRESO_DET d JOIN INV_SUMINISTRO_INGRESO_CAB c ON c.ID_SUMINISTRO_INGRESO_CAB = d.ID_SUMINISTRO_INGRESO_CAB
            WHERE d.ID_PRODUCTO = 20 AND c.ESTADO = 'C') AS INGRESOS,
           (SELECT NVL(SUM(a.CANTIDAD), 0) FROM INV_SUMINISTRO_AJUSTE a WHERE a.ID_PRODUCTO = 20) AS AJUSTES,
           (SELECT NVL(SUM(d.CANTIDAD), 0) FROM INV_SUMINISTRO_EGRESO_DET d JOIN INV_SUMINISTRO_EGRESO_CAB c ON c.ID_SUMINISTRO_EGRESO_CAB = d.ID_SUMINISTRO_EGRESO_CAB
            WHERE d.ID_PRODUCTO = 20 AND c.ESTADO_SOLICITUD = 'ENTREGADO') AS ENTREGADO,
           (SELECT NVL(SUM(EXISTENCIA), 0) FROM INV_SUMINISTRO_EXISTENCIA WHERE ID_PRODUCTO = 20) AS EXISTENCIA_TABLA
    FROM DUAL
);
-- Como leer el resultado:
--  * DIFERENCIA = 0  -> el stock cuadra con los movimientos; el problema era solo lo que mostraba la pantalla (filas duplicadas).
--  * DIFERENCIA > 0 y hay 2+ filas en la consulta 1 -> un ingreso o un despacho se aplico a TODAS las filas (se duplico).
--  * DIFERENCIA igual a una cantidad redonda (ej. 15) -> puede ser saldo inicial cargado al crear el producto, sin ingreso registrado.
