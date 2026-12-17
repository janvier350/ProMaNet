-- =====================================================================
-- Consultas para el informe 2026: actividad de soporte registrada en tickets de ProMaNet.
-- Ejecutar en Oracle (SQL Developer / Toad). Compatible con Oracle 11g (sin FETCH FIRST).
-- Cambiar el rango de fechas y el usuario tecnico si hace falta. Exportar cada resultado a CSV/Excel.
-- =====================================================================

-- 1) Tickets por mes y estado (todo el equipo de soporte)
SELECT TO_CHAR(FECHA_SOLICITUD,'YYYY-MM') AS MES, ESTADO, COUNT(*) AS TICKETS
FROM SOP_SOPORTE_CAB
WHERE FECHA_SOLICITUD >= DATE '2026-01-01' AND FECHA_SOLICITUD < DATE '2027-01-01'
GROUP BY TO_CHAR(FECHA_SOLICITUD,'YYYY-MM'), ESTADO
ORDER BY 1, 2;

-- 2) Tickets atendidos por tecnico (usa el tecnico asignado o, si no hay, el texto heredado)
SELECT NVL(u.NOMBRE || ' ' || u.APELLIDOS, c.TECNICO) AS TECNICO, COUNT(*) AS TICKETS
FROM SOP_SOPORTE_CAB c LEFT JOIN USUARIO u ON u.IDUSUARIO = c.ID_TECNICO_ASIGNADO
WHERE c.FECHA_SOLICITUD >= DATE '2026-01-01' AND c.FECHA_SOLICITUD < DATE '2027-01-01'
GROUP BY NVL(u.NOMBRE || ' ' || u.APELLIDOS, c.TECNICO)
ORDER BY 2 DESC;

-- 3) Tickets por departamento solicitante y prioridad
SELECT d.DEPARTAMENTO, c.PRIORIDAD, COUNT(*) AS TICKETS
FROM SOP_SOPORTE_CAB c
JOIN USUARIO us ON us.IDUSUARIO = c.IDUSUARIO
LEFT JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = us.ID_ADM_DEPARTAMENTO
WHERE c.FECHA_SOLICITUD >= DATE '2026-01-01' AND c.FECHA_SOLICITUD < DATE '2027-01-01'
GROUP BY d.DEPARTAMENTO, c.PRIORIDAD
ORDER BY 1, 2;

-- 4) Tiempo promedio de primera atencion y de cierre (en horas), por mes
SELECT TO_CHAR(FECHA_SOLICITUD,'YYYY-MM') AS MES,
       ROUND(AVG((FECHA_PRIMERA_ATENCION - FECHA_SOLICITUD) * 24), 1) AS HORAS_PRIMERA_ATENCION,
       ROUND(AVG((FECHA_REPORTE - FECHA_SOLICITUD) * 24), 1)          AS HORAS_HASTA_REPORTE,
       COUNT(*) AS TICKETS
FROM SOP_SOPORTE_CAB
WHERE FECHA_SOLICITUD >= DATE '2026-01-01' AND FECHA_SOLICITUD < DATE '2027-01-01'
GROUP BY TO_CHAR(FECHA_SOLICITUD,'YYYY-MM')
ORDER BY 1;

-- 5) LISTADO COMPLETO (el mas importante para clasificar por tipo: servidores, mantenimiento, asesorias, LAN/Wi-Fi, software...)
--    Exportar a Excel y enviarlo: yo clasifico cada ticket y armo las cifras y los ejemplos del informe.
SELECT c.IDSOPORTE,
       TO_CHAR(c.FECHA_SOLICITUD,'YYYY-MM-DD') AS FECHA,
       us.NOMBRE || ' ' || us.APELLIDOS         AS SOLICITANTE,
       d.DEPARTAMENTO,
       c.PRIORIDAD, c.ESTADO,
       c.SOPORTE   AS DESCRIPCION,
       c.REPORTE   AS REPORTE_TECNICO,
       TO_CHAR(c.FECHA_REPORTE,'YYYY-MM-DD') AS FECHA_CIERRE,
       NVL(t.NOMBRE || ' ' || t.APELLIDOS, c.TECNICO) AS TECNICO
FROM SOP_SOPORTE_CAB c
JOIN USUARIO us ON us.IDUSUARIO = c.IDUSUARIO
LEFT JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = us.ID_ADM_DEPARTAMENTO
LEFT JOIN USUARIO t ON t.IDUSUARIO = c.ID_TECNICO_ASIGNADO
WHERE c.FECHA_SOLICITUD >= DATE '2026-01-01' AND c.FECHA_SOLICITUD < DATE '2027-01-01'
ORDER BY c.FECHA_SOLICITUD;

-- 6) Solo MIS tickets atendidos (cambiar 'JVARAS' por el usuario si hace falta)
SELECT c.IDSOPORTE, TO_CHAR(c.FECHA_SOLICITUD,'YYYY-MM-DD') AS FECHA, c.SOPORTE AS DESCRIPCION, c.ESTADO, c.REPORTE AS REPORTE_TECNICO
FROM SOP_SOPORTE_CAB c
WHERE c.FECHA_SOLICITUD >= DATE '2026-01-01' AND c.FECHA_SOLICITUD < DATE '2027-01-01'
  AND (c.ID_TECNICO_ASIGNADO = (SELECT IDUSUARIO FROM USUARIO WHERE UPPER(USUARIO) = 'JVARAS')
       OR UPPER(c.TECNICO) LIKE '%VARAS%')
ORDER BY c.FECHA_SOLICITUD;

-- 7) Historial de incidencias (pasos registrados en cada ticket) por tipo, para ver el esfuerzo real
SELECT TO_CHAR(FECHA_HORA,'YYYY-MM') AS MES, TIPO, COUNT(*) AS REGISTROS
FROM SOP_SOPORTE_INCIDENCIA
WHERE FECHA_HORA >= DATE '2026-01-01' AND FECHA_HORA < DATE '2027-01-01'
GROUP BY TO_CHAR(FECHA_HORA,'YYYY-MM'), TIPO
ORDER BY 1, 2;

-- 8) Mantenimientos de equipos registrados en el año (preventivos y correctivos)
SELECT TO_CHAR(FECHA_MANT,'YYYY-MM') AS MES, TIPO, COUNT(*) AS MANTENIMIENTOS
FROM INV_MANTENIMIENTO
WHERE ESTADO = 'A' AND FECHA_MANT >= DATE '2026-01-01' AND FECHA_MANT < DATE '2027-01-01'
GROUP BY TO_CHAR(FECHA_MANT,'YYYY-MM'), TIPO
ORDER BY 1, 2;

-- 9) Uso de ProMaNet (para mostrar adopcion): usuarios activos y accesos por mes
--    (si LOG_ACTIVIDAD tiene datos desde octubre 2026, solo se ve desde esa fecha)
SELECT TO_CHAR(FECHA_HORA,'YYYY-MM') AS MES, COUNT(DISTINCT ID_USUARIO) AS USUARIOS_DISTINTOS, COUNT(*) AS ACCIONES
FROM LOG_ACTIVIDAD
GROUP BY TO_CHAR(FECHA_HORA,'YYYY-MM')
ORDER BY 1;
