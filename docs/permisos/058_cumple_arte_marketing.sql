-- =====================================================================
-- Cumpleanos: que MARKETING y TECNOLOGIA puedan entrar a Vacaciones > Cumpleanos
-- (VAC_Cumpleanos.jsp) para cargar el arte de felicitacion y las fechas de cumpleanos
-- de TODOS los empleados, sin darles el resto de la configuracion de Vacaciones.
--
--   CUMPLE_ARTE_GESTIONAR : ver la pagina de cumpleanos, subir/quitar el arte, probar el envio
--                           y editar dia/mes de cumpleanos de todos los empleados activos.
--
-- Se concede al DEPARTAMENTO (entran tambien los companeros nuevos). Ejecutar antes de desplegar.
-- =====================================================================
INSERT INTO APP_PERMISO (ID_PERMISO, CODIGO, MODULO, DESCRIPCION, ESTADO)
    SELECT NVL(MAX(ID_PERMISO), 0) + 1, 'CUMPLE_ARTE_GESTIONAR', 'VACACIONES',
           'Subir el arte de cumpleanos y mantener las fechas de cumpleanos de todos los empleados (Marketing / Tecnologia)', 'A'
    FROM APP_PERMISO WHERE NOT EXISTS (SELECT 1 FROM APP_PERMISO WHERE CODIGO = 'CUMPLE_ARTE_GESTIONAR');

INSERT INTO APP_DEPARTAMENTO_PERMISO (DEPARTAMENTO, ID_PERMISO, TIPO)
    SELECT 'MARKETING', p.ID_PERMISO, 'G' FROM APP_PERMISO p
    WHERE p.CODIGO = 'CUMPLE_ARTE_GESTIONAR'
      AND NOT EXISTS (SELECT 1 FROM APP_DEPARTAMENTO_PERMISO d WHERE UPPER(d.DEPARTAMENTO) = 'MARKETING' AND d.ID_PERMISO = p.ID_PERMISO);

INSERT INTO APP_DEPARTAMENTO_PERMISO (DEPARTAMENTO, ID_PERMISO, TIPO)
    SELECT 'TECNOLOGÍA', p.ID_PERMISO, 'G' FROM APP_PERMISO p
    WHERE p.CODIGO = 'CUMPLE_ARTE_GESTIONAR'
      AND NOT EXISTS (SELECT 1 FROM APP_DEPARTAMENTO_PERMISO d WHERE UPPER(d.DEPARTAMENTO) = 'TECNOLOGÍA' AND d.ID_PERMISO = p.ID_PERMISO);

COMMIT;

-- Verificacion (deben salir MARKETING y TECNOLOGÍA con tipo G):
SELECT d.DEPARTAMENTO, p.CODIGO, d.TIPO FROM APP_DEPARTAMENTO_PERMISO d JOIN APP_PERMISO p ON p.ID_PERMISO = d.ID_PERMISO
WHERE p.CODIGO = 'CUMPLE_ARTE_GESTIONAR';
-- Los permisos se cargan al iniciar sesion: quienes ya estan conectados deben salir y volver a entrar.
