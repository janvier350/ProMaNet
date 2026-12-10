-- =====================================================================
-- Anticipos: boton "Anular" para quien solicita (Control y Auditoria).
-- El anticipo anulado queda con ESTADO = 'ANULADO' en CTRL_ANTICIPOS / AUD_ANTICIPOS (VARCHAR2(20), cabe).
-- No hace falta crear nada, SALVO que alguna de las tablas tenga una restriccion CHECK que limite ESTADO a PENDIENTE/PAGADO.
-- Revisar antes de desplegar (debe devolver 0 filas o una condicion que ya incluya 'ANULADO'):
-- =====================================================================
SELECT table_name, constraint_name, search_condition
FROM user_constraints
WHERE table_name IN ('CTRL_ANTICIPOS', 'AUD_ANTICIPOS') AND constraint_type = 'C'
  AND UPPER(search_condition) LIKE '%ESTADO%';

-- Si aparece una restriccion que NO incluya 'ANULADO', quitarla y recrearla (ajustar los nombres a los devueltos arriba):
-- ALTER TABLE CTRL_ANTICIPOS DROP CONSTRAINT <nombre>;
-- ALTER TABLE CTRL_ANTICIPOS ADD CONSTRAINT CK_CTRL_ANTICIPOS_ESTADO CHECK (ESTADO IN ('PENDIENTE','PAGADO','ANULADO'));
-- ALTER TABLE AUD_ANTICIPOS DROP CONSTRAINT <nombre>;
-- ALTER TABLE AUD_ANTICIPOS ADD CONSTRAINT CK_AUD_ANTICIPOS_ESTADO CHECK (ESTADO IN ('PENDIENTE','PAGADO','ANULADO'));
