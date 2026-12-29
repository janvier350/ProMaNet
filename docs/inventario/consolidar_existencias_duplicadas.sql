-- =====================================================================
-- Deja UNA sola fila de existencia por producto (con la suma de las que tenia).
-- Ejecutar solo despues de revisar docs/inventario/diagnostico_stock_producto.sql. Hace respaldo antes de tocar nada.
-- IMPORTANTE: esto unifica las filas pero NO corrige un descuadre real. Si la conciliacion mostro diferencia, contar fisicamente
-- el producto y usar «Agregar stock (ajuste)» en Existencias para dejar la cifra correcta.
-- =====================================================================

-- 0) Respaldo (cambiar la fecha del nombre)
CREATE TABLE INV_SUM_EXISTENCIA_BK_20261229 AS SELECT * FROM INV_SUMINISTRO_EXISTENCIA;

-- 1) La fila mas antigua de cada producto repetido pasa a tener la suma
UPDATE INV_SUMINISTRO_EXISTENCIA e
   SET EXISTENCIA = (SELECT SUM(x.EXISTENCIA) FROM INV_SUMINISTRO_EXISTENCIA x WHERE x.ID_PRODUCTO = e.ID_PRODUCTO)
 WHERE e.ID_SUMINISTRO_EXISTENCIA IN (SELECT MIN(ID_SUMINISTRO_EXISTENCIA) FROM INV_SUMINISTRO_EXISTENCIA GROUP BY ID_PRODUCTO HAVING COUNT(*) > 1);

-- 2) Se borran las demas filas repetidas
DELETE FROM INV_SUMINISTRO_EXISTENCIA
 WHERE ID_SUMINISTRO_EXISTENCIA NOT IN (SELECT MIN(ID_SUMINISTRO_EXISTENCIA) FROM INV_SUMINISTRO_EXISTENCIA GROUP BY ID_PRODUCTO);

-- Verificar: no debe devolver filas
SELECT ID_PRODUCTO, COUNT(*) FROM INV_SUMINISTRO_EXISTENCIA GROUP BY ID_PRODUCTO HAVING COUNT(*) > 1;

COMMIT;

-- 3) (Recomendado) Impedir que vuelva a pasar: una sola fila de existencia por producto
-- CREATE UNIQUE INDEX UX_INV_SUM_EXIST_PRODUCTO ON INV_SUMINISTRO_EXISTENCIA (ID_PRODUCTO);
