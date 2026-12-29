-- =====================================================================
-- Repuestos de equipos, fases 2 y 3 (requiere haber ejecutado el 061).
--
--  * INV_REPUESTO.ID_USUARIO_ASIGNADO / DEPARTAMENTO / EMPRESA: a quien tenia el equipo y a que departamento y empresa se carga el
--    gasto, FIJADOS al momento de registrar el repuesto. Asi, si despues el equipo o el usuario cambian de departamento, los gastos
--    anteriores se quedan en el departamento donde ocurrieron (el sistema no guarda historial de cambios de departamento de los usuarios,
--    por eso no se puede reconstruir despues "quien estaba donde").
--  * INV_EQUIPOS.VALOR_COMPRA: precio de compra del equipo, para la alerta "reparar o reponer" (gasto acumulado vs valor).
--  Los repuestos ya registrados se completan con el equipo/usuario que lo tenia en la fecha del cambio.
-- =====================================================================
ALTER TABLE INV_REPUESTO ADD (ID_USUARIO_ASIGNADO NUMBER, DEPARTAMENTO VARCHAR2(60), EMPRESA VARCHAR2(100));
ALTER TABLE INV_EQUIPOS ADD (VALOR_COMPRA NUMBER(10,2));

-- Completar los registros anteriores
DECLARE
    v_usr   NUMBER;
    v_dep   VARCHAR2(60);
    v_emp   VARCHAR2(100);
BEGIN
    FOR r IN (SELECT ID_REPUESTO, IDINVEQUIPO, FECHA FROM INV_REPUESTO WHERE DEPARTAMENTO IS NULL) LOOP
        v_usr := NULL; v_dep := NULL; v_emp := NULL;
        BEGIN
            SELECT IDUSUARIO INTO v_usr FROM (
                SELECT a.IDUSUARIO FROM INV_ASIGNACION a
                 WHERE a.IDINVEQUIPO = r.IDINVEQUIPO AND TRUNC(a.FECHAASIGNACION) <= r.FECHA
                   AND (a.FECHADEVOLUCION IS NULL OR TRUNC(a.FECHADEVOLUCION) >= r.FECHA)
                 ORDER BY a.FECHAASIGNACION DESC) WHERE ROWNUM = 1;
        EXCEPTION WHEN NO_DATA_FOUND THEN v_usr := NULL; END;
        IF v_usr IS NOT NULL THEN
            BEGIN
                SELECT d.DEPARTAMENTO INTO v_dep FROM USUARIO u JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = u.ID_ADM_DEPARTAMENTO WHERE u.IDUSUARIO = v_usr;
            EXCEPTION WHEN NO_DATA_FOUND THEN v_dep := NULL; END;
        END IF;
        SELECT e.EMPRESA, NVL(v_dep, e.DEPARTAMENTO) INTO v_emp, v_dep FROM INV_EQUIPOS e WHERE e.IDINVEQUIPO = r.IDINVEQUIPO;
        UPDATE INV_REPUESTO SET ID_USUARIO_ASIGNADO = v_usr, DEPARTAMENTO = NVL(v_dep, 'SIN ASIGNAR'), EMPRESA = v_emp WHERE ID_REPUESTO = r.ID_REPUESTO;
    END LOOP;
    COMMIT;
END;
/

-- Verificacion
SELECT COUNT(*) AS REPUESTOS, SUM(CASE WHEN DEPARTAMENTO IS NULL THEN 1 ELSE 0 END) AS SIN_DEPARTAMENTO FROM INV_REPUESTO;
