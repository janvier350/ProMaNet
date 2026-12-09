-- =====================================================================
-- Felicitacion de cumpleanos por correo con "arte" propio de cada usuario.
--
--  * USUARIO_CUMPLE_ARTE : la imagen (PNG / JPG / GIF) de cada usuario, que se sube al crearlo o desde Vacaciones > Cumpleanos.
--  * CUMPLE_ENVIO        : registro de felicitaciones ya enviadas (usuario + anio) para no repetirlas.
-- El correo sale el dia del cumpleanos a las 6:00 a TODOS los usuarios activos con correo (si cae sabado, el viernes anterior;
-- si cae domingo, el lunes siguiente). Se enciende en db.properties del servidor de produccion:
--     cumple.envio=S             (por defecto apagado)
--     cumple.envio.hora=6        (hora de envio, 0 a 23; por defecto 6)
--     cumple.aviso.prueba=correo@dominio   (opcional: todo va solo a esa direccion y no se marca como enviado)
-- Requiere USUARIO_CUMPLE (script 051). Ejecutar en el esquema de la aplicacion.
-- =====================================================================
CREATE TABLE USUARIO_CUMPLE_ARTE (
    ID_USUARIO NUMBER        NOT NULL,
    ARTE       BLOB          NOT NULL,
    MIME       VARCHAR2(30)  NOT NULL,
    NOMBRE     VARCHAR2(200),
    BYTES      NUMBER,
    FECHA_SUBE DATE          DEFAULT SYSDATE NOT NULL,
    ID_SUBE    NUMBER,
    CONSTRAINT PK_USUARIO_CUMPLE_ARTE PRIMARY KEY (ID_USUARIO)
);

CREATE TABLE CUMPLE_ENVIO (
    ID_USUARIO  NUMBER NOT NULL,
    ANIO        NUMBER(4) NOT NULL,
    FECHA_ENVIO DATE DEFAULT SYSDATE NOT NULL,
    DESTINATARIOS NUMBER,
    CONSTRAINT PK_CUMPLE_ENVIO PRIMARY KEY (ID_USUARIO, ANIO)
);
