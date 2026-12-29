-- =====================================================================
-- Conciliacion de existencias de TODOS los productos: lo que dice la tabla de existencias vs lo que resulta de los movimientos
-- (ingresos cerrados + ajustes - egresos entregados). Solo lectura. Oracle 11g.
-- Muestra los productos con filas repetidas o con diferencia. Revisar antes de corregir con corregir_existencias_duplicadas.sql
-- =====================================================================

-- 1) Resumen por producto
SELECT p.ID_PRODUCTO, p.DESCRIPCION, ex.FILAS, ex.SUMA_TABLA, NVL(mv.ESPERADO, 0) AS ESPERADO, ex.SUMA_TABLA - NVL(mv.ESPERADO, 0) AS DIFERENCIA
FROM INV_PRODUCTO p
JOIN (SELECT ID_PRODUCTO, COUNT(*) AS FILAS, SUM(EXISTENCIA) AS SUMA_TABLA FROM INV_SUMINISTRO_EXISTENCIA GROUP BY ID_PRODUCTO) ex ON ex.ID_PRODUCTO = p.ID_PRODUCTO
LEFT JOIN (
    SELECT ID_PRODUCTO, SUM(CANT) AS ESPERADO FROM (
        SELECT d.ID_PRODUCTO, d.CANTIDAD AS CANT FROM INV_SUMINISTRO_INGRESO_DET d
          JOIN INV_SUMINISTRO_INGRESO_CAB c ON c.ID_SUMINISTRO_INGRESO_CAB = d.ID_SUMINISTRO_INGRESO_CAB WHERE c.ESTADO = 'C'
        UNION ALL
        SELECT a.ID_PRODUCTO, a.CANTIDAD FROM INV_SUMINISTRO_AJUSTE a
        UNION ALL
        SELECT d.ID_PRODUCTO, -d.CANTIDAD FROM INV_SUMINISTRO_EGRESO_DET d
          JOIN INV_SUMINISTRO_EGRESO_CAB c ON c.ID_SUMINISTRO_EGRESO_CAB = d.ID_SUMINISTRO_EGRESO_CAB WHERE c.ESTADO_SOLICITUD = 'ENTREGADO'
    ) GROUP BY ID_PRODUCTO
) mv ON mv.ID_PRODUCTO = p.ID_PRODUCTO
WHERE ex.FILAS > 1 OR ex.SUMA_TABLA <> NVL(mv.ESPERADO, 0)
ORDER BY p.ID_PRODUCTO;

-- 2) Las filas de existencia de los productos con filas repetidas (para ver cual coincide con ESPERADO y cual sobra)
SELECT e.ID_PRODUCTO, p.DESCRIPCION, e.ID_SUMINISTRO_EXISTENCIA, e.EXISTENCIA
FROM INV_SUMINISTRO_EXISTENCIA e JOIN INV_PRODUCTO p ON p.ID_PRODUCTO = e.ID_PRODUCTO
WHERE e.ID_PRODUCTO IN (SELECT ID_PRODUCTO FROM INV_SUMINISTRO_EXISTENCIA GROUP BY ID_PRODUCTO HAVING COUNT(*) > 1)
ORDER BY e.ID_PRODUCTO, e.ID_SUMINISTRO_EXISTENCIA;
