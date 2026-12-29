-- =====================================================================
-- Corregir productos con filas de existencia repetidas.
--
-- ¡NO sumar las filas a ciegas! Ejemplo real (producto 20): filas 33 y -8, los movimientos dan ESPERADO = 33. La fila de -8 sobra;
-- sumarlas dejaria 25, que es incorrecto. Primero ejecutar conciliar_existencias_todos.sql y decidir, producto por producto:
--   a) Una de las filas coincide con ESPERADO  -> se borran las demas filas (caso del producto 20).
--   b) Ninguna coincide                        -> se deja UNA fila con el valor ESPERADO (o con el conteo fisico).
-- Si el valor final difiere de lo que dicen los movimientos (porque contaste fisicamente), registrarlo despues desde la pantalla
-- Existencias > «Agregar stock (ajuste)», para que quede el rastro del ajuste.
-- =====================================================================

-- 0) Respaldo (cambiar la fecha del nombre)
CREATE TABLE INV_SUM_EXISTENCIA_BK_20261229 AS SELECT * FROM INV_SUMINISTRO_EXISTENCIA;

-- 1a) Producto 20 de la galleta: la fila 10 (33) coincide con los movimientos; se borra la fila 13 (-8)
DELETE FROM INV_SUMINISTRO_EXISTENCIA WHERE ID_PRODUCTO = 20 AND ID_SUMINISTRO_EXISTENCIA = 13;

-- 1b) Plantilla para un producto donde ninguna fila coincide (cambiar PRODUCTO y VALOR):
-- UPDATE INV_SUMINISTRO_EXISTENCIA SET EXISTENCIA = VALOR
--  WHERE ID_SUMINISTRO_EXISTENCIA = (SELECT MIN(ID_SUMINISTRO_EXISTENCIA) FROM INV_SUMINISTRO_EXISTENCIA WHERE ID_PRODUCTO = PRODUCTO);
-- DELETE FROM INV_SUMINISTRO_EXISTENCIA WHERE ID_PRODUCTO = PRODUCTO
--    AND ID_SUMINISTRO_EXISTENCIA <> (SELECT MIN(ID_SUMINISTRO_EXISTENCIA) FROM INV_SUMINISTRO_EXISTENCIA WHERE ID_PRODUCTO = PRODUCTO);

-- Verificar el producto corregido
SELECT ID_SUMINISTRO_EXISTENCIA, ID_PRODUCTO, EXISTENCIA FROM INV_SUMINISTRO_EXISTENCIA WHERE ID_PRODUCTO = 20;

COMMIT;

-- 2) (Recomendado, cuando ya no quede ningun producto con filas repetidas) impedir que vuelva a pasar:
-- CREATE UNIQUE INDEX UX_INV_SUM_EXIST_PRODUCTO ON INV_SUMINISTRO_EXISTENCIA (ID_PRODUCTO);
