-- =====================================================================
-- Pop-up del arte de cumpleanos al iniciar ProMaNet (Mi dia).
-- El dia en que sale el correo de felicitacion (el del cumpleanos; si cae sabado, el viernes; si cae domingo, el lunes)
-- cada usuario ve el arte del cumpleanero en una ventana emergente, UNA sola vez por persona y por cumpleanero.
-- CUMPLE_ARTE_VISTA registra quien ya lo vio. Sin esta tabla el pop-up se muestra una vez por sesion.
-- Ejecutar en el esquema de la aplicacion antes de desplegar.
-- =====================================================================
CREATE TABLE CUMPLE_ARTE_VISTA (
    ID_USUARIO  NUMBER NOT NULL,   -- quien lo vio
    ID_CUMPLE   NUMBER NOT NULL,   -- el cumpleanero
    ANIO        NUMBER(4) NOT NULL,
    FECHA_VISTA DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_CUMPLE_ARTE_VISTA PRIMARY KEY (ID_USUARIO, ID_CUMPLE, ANIO)
);
