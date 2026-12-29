-- =====================================================================
-- Repuestos y reparaciones de equipos (fase 1).
--
-- Cada cambio de componente (memoria, disco, bateria, pantalla, teclado, bisagra, mainboard...) o reparacion con costo
-- se registra ligado al EQUIPO y, si viene de un ticket, tambien al TICKET. Se guardan fotos (del repuesto/trabajo y de la
-- factura) como BLOB y se calcula el total gastado por equipo.
--
--   INV_REPUESTO       : un renglon por repuesto/reparacion (cantidad x costo unitario; el costo puede quedar vacio y completarse despues)
--   INV_REPUESTO_FOTO  : fotos del renglon (ETIQUETA = REPUESTO o FACTURA)
--
-- Permisos (se conceden al departamento TECNOLOGIA, incluidos los pasantes):
--   INVENTARIO_REPUESTOS_VER        ver el historial de repuestos y sus costos
--   INVENTARIO_REPUESTOS_GESTIONAR  registrar, corregir el costo y anular repuestos
--
-- EJECUTAR ANTES DE DESPLEGAR. Quienes ya tengan sesion abierta deben salir y volver a entrar.
-- =====================================================================

CREATE TABLE INV_REPUESTO (
    ID_REPUESTO          NUMBER         NOT NULL,
    IDINVEQUIPO          NUMBER         NOT NULL,
    IDSOPORTE            NUMBER,                         -- ticket de origen (opcional)
    FECHA                DATE           NOT NULL,        -- fecha del cambio o reparacion
    TIPO                 VARCHAR2(20)   NOT NULL,
    DESCRIPCION          VARCHAR2(300)  NOT NULL,
    CANTIDAD             NUMBER(3)      DEFAULT 1 NOT NULL,
    COSTO_UNITARIO       NUMBER(10,2),                   -- NULL = falta costo
    PROVEEDOR            VARCHAR2(150),
    NRO_FACTURA          VARCHAR2(60),
    GARANTIA_HASTA       DATE,
    OBSERVACIONES        VARCHAR2(500),                  -- mejoras realizadas, detalles
    ID_USUARIO_REGISTRA  NUMBER,
    FECHA_REGISTRO       DATE           DEFAULT SYSDATE NOT NULL,
    ESTADO               CHAR(1)        DEFAULT 'A' NOT NULL,
    CONSTRAINT PK_INV_REPUESTO PRIMARY KEY (ID_REPUESTO),
    CONSTRAINT FK_INV_REPUESTO_EQUIPO FOREIGN KEY (IDINVEQUIPO) REFERENCES INV_EQUIPOS(IDINVEQUIPO),
    CONSTRAINT CK_INV_REPUESTO_TIPO CHECK (TIPO IN ('MEMORIA','DISCO','BATERIA','PANTALLA','TECLADO','BISAGRA','MAINBOARD','CARGADOR','SERVICIO','OTRO')),
    CONSTRAINT CK_INV_REPUESTO_ESTADO CHECK (ESTADO IN ('A','X')),
    CONSTRAINT CK_INV_REPUESTO_CANT CHECK (CANTIDAD BETWEEN 1 AND 99),
    CONSTRAINT CK_INV_REPUESTO_COSTO CHECK (COSTO_UNITARIO IS NULL OR COSTO_UNITARIO >= 0)
);
CREATE INDEX IX_INV_REPUESTO_EQUIPO ON INV_REPUESTO (IDINVEQUIPO, FECHA);
CREATE INDEX IX_INV_REPUESTO_SOPORTE ON INV_REPUESTO (IDSOPORTE);

CREATE TABLE INV_REPUESTO_FOTO (
    ID_FOTO      NUMBER         NOT NULL,
    ID_REPUESTO  NUMBER         NOT NULL,
    ETIQUETA     VARCHAR2(10)   DEFAULT 'REPUESTO' NOT NULL,
    FOTO         BLOB           NOT NULL,
    MIME         VARCHAR2(30)   NOT NULL,
    NOMBRE       VARCHAR2(200),
    BYTES        NUMBER,
    FECHA_SUBE   DATE           DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_INV_REPUESTO_FOTO PRIMARY KEY (ID_FOTO),
    CONSTRAINT FK_INV_REP_FOTO_REP FOREIGN KEY (ID_REPUESTO) REFERENCES INV_REPUESTO(ID_REPUESTO),
    CONSTRAINT CK_INV_REP_FOTO_ETQ CHECK (ETIQUETA IN ('REPUESTO','FACTURA'))
);
CREATE INDEX IX_INV_REP_FOTO_REP ON INV_REPUESTO_FOTO (ID_REPUESTO);

-- Permisos ----------------------------------------------------------------------
INSERT INTO APP_PERMISO (ID_PERMISO, CODIGO, MODULO, DESCRIPCION, ESTADO)
    SELECT NVL(MAX(ID_PERMISO), 0) + 1, 'INVENTARIO_REPUESTOS_VER', 'INVENTARIO',
           'Ver el historial de repuestos y reparaciones de cada equipo, con fotos y costos', 'A'
    FROM APP_PERMISO WHERE NOT EXISTS (SELECT 1 FROM APP_PERMISO WHERE CODIGO = 'INVENTARIO_REPUESTOS_VER');
INSERT INTO APP_PERMISO (ID_PERMISO, CODIGO, MODULO, DESCRIPCION, ESTADO)
    SELECT NVL(MAX(ID_PERMISO), 0) + 1, 'INVENTARIO_REPUESTOS_GESTIONAR', 'INVENTARIO',
           'Registrar repuestos y reparaciones de equipos, completar su costo y anularlos', 'A'
    FROM APP_PERMISO WHERE NOT EXISTS (SELECT 1 FROM APP_PERMISO WHERE CODIGO = 'INVENTARIO_REPUESTOS_GESTIONAR');

INSERT INTO APP_DEPARTAMENTO_PERMISO (DEPARTAMENTO, ID_PERMISO, TIPO)
    SELECT 'TECNOLOGÍA', p.ID_PERMISO, 'G' FROM APP_PERMISO p
    WHERE p.CODIGO IN ('INVENTARIO_REPUESTOS_VER', 'INVENTARIO_REPUESTOS_GESTIONAR')
      AND NOT EXISTS (SELECT 1 FROM APP_DEPARTAMENTO_PERMISO d WHERE UPPER(d.DEPARTAMENTO) = 'TECNOLOGÍA' AND d.ID_PERMISO = p.ID_PERMISO);

-- Y a jvaras y cvaras de forma individual (por si su departamento en USUARIO no es TECNOLOGIA)
MERGE INTO APP_USUARIO_PERMISO up
USING (
    SELECT u.IDUSUARIO, p.ID_PERMISO FROM USUARIO u, APP_PERMISO p
    WHERE UPPER(u.USUARIO) IN ('JVARAS', 'CVARAS')
      AND p.CODIGO IN ('INVENTARIO_REPUESTOS_VER', 'INVENTARIO_REPUESTOS_GESTIONAR')
) src
ON (up.IDUSUARIO = src.IDUSUARIO AND up.ID_PERMISO = src.ID_PERMISO)
WHEN NOT MATCHED THEN INSERT (IDUSUARIO, ID_PERMISO, TIPO) VALUES (src.IDUSUARIO, src.ID_PERMISO, 'G');

COMMIT;

-- Verificacion
SELECT d.DEPARTAMENTO, p.CODIGO, d.TIPO FROM APP_DEPARTAMENTO_PERMISO d JOIN APP_PERMISO p ON p.ID_PERMISO = d.ID_PERMISO
WHERE p.CODIGO LIKE 'INVENTARIO_REPUESTOS%';
