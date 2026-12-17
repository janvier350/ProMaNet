---
title: "INFORME ANUAL DE SOPORTE TÉCNICO — AÑO 2026"
author: "Santiago Varas Herrera — Overclocking"
date: "[COMPLETAR: fecha de entrega] de diciembre de 2026"
---

> **Cómo leer este borrador.** Sigue la estructura de los informes 2024 y enero–julio 2025. Lo que está en **[COMPLETAR]** o **[CONFIRMAR]** lo debes aportar o validar tú: viene de actividades fuera de ProMaNet (servidores, equipos, redes, otras aplicaciones) o de datos que el repositorio no tiene. Las fechas de ProMaNet salen del historial de cambios del repositorio (mayo–diciembre 2026); lo anterior a mayo no está en ese historial.

# Resumen Ejecutivo

**Servicios de Soporte Técnico y Desarrollo IT — Año 2026**
**Responsable:** Ing. Santiago Varas Herrera – Overclocking

Durante 2026 se brindó soporte técnico integral (servidores, mantenimiento preventivo y correctivo de equipos, asesorías, soluciones de red LAN y Wi‑Fi) y se desarrollaron nuevas funcionalidades en las aplicaciones en producción. El mayor esfuerzo estuvo en **ProMaNet**, que pasó de ser una herramienta de agenda y proyectos a una plataforma de gestión administrativa con **permisos por rol, departamento y usuario**, y con módulos propios para inventarios, soporte, vacaciones, anticipos, movilización, legal y capacitaciones.

**Principales logros:**

- **Plataforma de permisos y seguridad:** control de acceso por rol, departamento y usuario, Panel de Sistemas, matriz de accesos y registro de actividad de usuarios.
- **Nuevos módulos en ProMaNet:** Inventario de suministros, de equipos (con mantenimiento preventivo y periféricos), Soportes (tickets con historial), Vacaciones, Anticipos de Auditoría y Control, Movilización, Legal (control y seguimiento y agenda), Capacitaciones y Horario de clases.
- **Tablero «Mi día»** personalizado por usuario: pendientes, novedades, cumpleaños, ausentes y calendario de vacaciones.
- **Comunicación automática por correo:** bienvenida de usuarios, recuperación de clave, avisos de anticipos, recordatorios de agenda legal y felicitación de cumpleaños.
- **Manuales de usuario y guías rápidas** dentro de la aplicación.
- **[COMPLETAR]** Logros de soporte e infraestructura (servidores, respaldos, redes, equipos).
- **[COMPLETAR]** Logros de las otras aplicaciones (Detallia, Tango, GastReport, TODO_ZEN u otras que correspondan).

# Antecedente

En este informe se detallan las actividades y proyectos completados más relevantes, así como los pendientes, en el área de soporte técnico y desarrollo de software del departamento de sistemas durante el **año 2026**. Se incluyen además los objetivos cumplidos y pendientes del informe anterior (enero–julio 2025) y las propuestas para el próximo año.

# Desarrollo

## I. Actividades y Proyectos Completados

### A. Aplicación ProMaNet

**1. Control de acceso y seguridad (módulo de permisos).** Se reemplazó el control por cargo por un sistema de permisos por **rol, departamento y usuario**; se corrigieron accesos indebidos detectados en una revisión de seguridad; se creó el **Panel de Sistemas** (usuarios, permisos por usuario y por departamento) y una **matriz de accesos** que muestra quién tiene acceso a qué módulo. Se agregó un **tablero de actividad de usuarios** (uso por departamento y tipo de dispositivo).

- Fecha de Inicio: Julio
- Fecha de Finalización: Octubre
- Resultados: cada persona ve solo lo que le corresponde; los cambios de permisos se hacen desde pantalla, sin intervenir la base de datos, y existe trazabilidad de quién hace qué.

**2. Inventario de suministros.** Ingreso de facturas, solicitud y despacho de suministros con comprobante de egreso, existencias con alertas de compra y gráficos, historial por departamento, ajuste de stock con historial y ocultar productos sin stock.

- Fecha de Inicio: Junio
- Fecha de Finalización: Octubre
- Resultados: control del consumo de suministros por departamento y alertas antes de quedarse sin stock. **[CONFIRMAR]** Cierra el pendiente «Inventario de suministros» del informe 2025 (avance 70 %).

**3. Inventario de equipos, periféricos y mantenimiento preventivo.** Estado «Backup Oficina» con custodio, acta de entrega con foto del equipo, módulo de **periféricos** (mouse, teclado, cargador), filtros y exportación a Excel/PDF con encabezado institucional y **seguimiento de mantenimiento preventivo** (periodicidad automática, aviso al usuario, solicitud por ticket y programación escalonada).

- Fecha de Inicio: Septiembre
- Fecha de Finalización: Noviembre
- Resultados: trazabilidad de cada equipo y de su custodio, y mantenimientos preventivos planificados en vez de reactivos.

**4. Soportes (tickets) rediseñados.** Permisos granulares, lista unificada, pantalla «Atender» con **historial de incidencias**, «Mis tickets» para que el usuario vea estado e historial, métricas y creación de tickets en nombre de otro ejecutivo. Dictado por voz en el formulario de solicitud.

- Fecha de Inicio: Junio
- Fecha de Finalización: Octubre
- Resultados: seguimiento completo de cada solicitud y base de datos para medir tiempos de atención. **[COMPLETAR con cifras de tickets del año: ver consultas SQL.]**

**5. Módulo de Vacaciones.** Fecha de ingreso y jefe directo por empleado, motor de cálculo de saldo (Art. 69 del Código de Trabajo, factor 15/11), solicitud con validaciones, aprobación del jefe y de Administración, **documento imprimible con firmas**, solicitudes anticipadas y de días ya gozados, permisos por horas con descargo a vacaciones, grupos de gestión por oficina, tablero con gráficos y calendario anual. En diciembre se agregó **editar y cancelar** una solicitud mientras el jefe no la apruebe.

- Fecha de Inicio: Agosto
- Fecha de Finalización: Diciembre
- Resultados: proceso de vacaciones digital, con saldo claro para cada persona y menos papel.

**6. Anticipos de sueldo (Auditoría y Control).** Módulo nuevo para Auditoría, historial de fechas de corte con «ver pagados», edición del monto mientras el plazo está abierto, **aviso automático por correo** al abrir el plazo, y **anulación** de un anticipo por el solicitante.

- Fecha de Inicio: Agosto
- Fecha de Finalización: Diciembre
- Resultados: proceso ordenado con plazos claros; el personal es avisado de la apertura del plazo sin intervención manual.

**7. Movilización.** Calendario de solicitudes con destinos, motivos y movilizadores, estados (pendiente, aprobada, movilizado) y reagendado.

- Fecha de Inicio: Julio
- Fecha de Finalización: Agosto
- Resultados: programación visible de movilizaciones y menos cruces de agenda.

**8. Módulo Legal.** Control y seguimiento de investigaciones previas y de EXPEL, y **Agenda legal** (calendario con tipos de evento, series de fechas, estados con justificación, vínculo a casos, exportación y **recordatorio por correo**).

- Fecha de Inicio: Julio
- Fecha de Finalización: Noviembre
- Resultados: el departamento Legal controla casos y audiencias en un solo lugar y recibe recordatorios de sus eventos próximos.

**9. Capacitaciones.** Registro de seminarios y su facturación por compañía, con exportación a Excel y PDF.

- Fecha de Inicio: Julio
- Fecha de Finalización: Agosto
- Resultados: control de capacitaciones facturadas.

**10. Tablero «Mi día» y comunicación.** Panel personalizado por usuario (hoy para ti, pendientes, novedades dirigidas con ventana emergente, cumpleaños, ausentes, aniversarios, calendario anual), tarjetas reordenables, **horario de clases** con aprobación y avisos, **felicitación de cumpleaños por correo con arte propio** de cada usuario, correo de bienvenida automático y recuperación de clave por correo.

- Fecha de Inicio: Agosto
- Fecha de Finalización: Diciembre
- Resultados: cada usuario encuentra al ingresar lo que necesita hacer hoy; mejor comunicación interna.

**11. Manuales, marca y experiencia de usuario.** Área central de **manuales** con guías rápidas por módulo, kit de marca ProMaNet, páginas de error rediseñadas (sesión expirada, acceso no permitido y 404) y aviso de protección de datos personales (LOPDP) en el inicio de sesión.

- Fecha de Inicio: Junio
- Fecha de Finalización: Diciembre
- Resultados: menos consultas repetidas a soporte y una imagen uniforme.

**12. Base de datos y despliegue.** Documentación de la estructura (scripts Oracle y MySQL), DDL limpio y configuración de conexión externalizada para una futura migración a Oracle Autonomous Database. En el año se aplicaron **60 scripts de base de datos** versionados.

- Fecha de Inicio: Julio
- Fecha de Finalización: Octubre
- Resultados: cambios de base de datos documentados y repetibles. **[CONFIRMAR]** Estado real de la migración a la nube.

*Dato de respaldo:* de mayo a diciembre el repositorio registra más de **300 cambios** aplicados a ProMaNet.

### B. Soporte técnico e infraestructura **[COMPLETAR]**

*Aquí van las actividades que no están en ProMaNet. Estructura sugerida (una entrada por actividad, con fechas y resultado):*

1. **Servidores y respaldos** (Nextcloud, servidores locales, repositorio de capacitación): **[COMPLETAR]**
2. **Mantenimiento de equipos** (preventivo y correctivo, reacondicionamientos, altas y bajas): **[COMPLETAR]**
3. **Redes LAN y Wi‑Fi** (oficinas 401, 403 y Romería): **[COMPLETAR]**
4. **Asesorías técnicas y soporte a usuarios:** **[COMPLETAR con cifras de tickets]**
5. **Correo y hosting** (incidencias, buzones, dominios): **[COMPLETAR]**
6. **Sitios web** (buadnet.com.ec y otros): **[COMPLETAR]**

### C. Otras aplicaciones **[COMPLETAR]**

*Para cada aplicación: qué es, qué se hizo en 2026, fechas, resultado y una captura.*

- **Detallia:** **[COMPLETAR]**
- **Tango:** **[COMPLETAR]**
- **GastReport / TODO_ZEN / otras:** **[COMPLETAR]**

## II. Objetivos del informe anterior (enero–julio 2025)

### Cumplidos

| Objetivo planteado | Estado en 2026 |
|---|---|
| Terminar el módulo de Inventario de suministros | **Cumplido** (jun–oct 2026) **[CONFIRMAR]** |
| Terminar de desarrollar funcionalidades de gestión de proyectos y del ámbito administrativo | Parcial: nuevos módulos de gestión (vacaciones, anticipos, movilización, legal, capacitaciones) |
| Manual de procedimientos y aceptación de datos personales | Parcial: aviso LOPDP en el inicio de sesión (jun 2026) **[CONFIRMAR manual y aceptación]** |

### Pendientes del informe anterior **[CONFIRMAR avance %]**

1. Inventario para Marketing — avance en 2025: 30 %. Hoy: **[CONFIRMAR]**.
2. Configurar en oficina Romería los usuarios de Auditoría y Administración — avance en 2025: 80 %. Hoy: **[CONFIRMAR]**.
3. Habilitar plataforma de correos masivos para promocionales — **[CONFIRMAR]**.
4. Nuevos requerimientos del SRI en GastReport — **[CONFIRMAR]**.

## III. Actividades y Proyectos Pendientes (2026)

1. **ProMaNet — recordatorios de anticipos:** confirmación al solicitar, aviso de pago y recordatorio de cierre del plazo. Avance: **[CONFIRMAR]**.
2. **ProMaNet — Agenda legal:** mover toda una serie de fechas en un solo paso.
3. **ProMaNet — Vacaciones:** cancelar vacaciones ya aprobadas (requiere flujo con aprobación de Administración).
4. **ProMaNet — migración a la nube:** **[CONFIRMAR estado]**.
5. **[COMPLETAR]** Pendientes de infraestructura y de otras aplicaciones.

## IV. Desafíos y Soluciones

### 1. Desafíos encarados **[CONFIRMAR / COMPLETAR]**

- Compatibilidad con la versión de Oracle en producción (sin funciones modernas de paginación), resuelta adaptando las consultas.
- Control de acceso heredado por cargo, que dejaba pantallas visibles a quien no correspondía: sustituido por el módulo de permisos.
- Rebotes de correo por **buzón lleno** en el hosting de Latinconsulting (límite de espacio e inodos), que impidió entregar avisos a una usuaria; y direcciones inválidas en la base de usuarios que bloqueaban envíos masivos (ahora el sistema entrega a las válidas y registra las rechazadas).
- Despliegue manual desde un equipo de oficina, con riesgo de diferencias entre versiones.
- **[COMPLETAR]** Cortes eléctricos, robos de equipos, servidores caídos u otros retos del año.

## V. Mejoras Propuestas

### 1. Áreas de mejora identificadas

- Ambiente de pruebas separado de producción y despliegue automatizado.
- Respaldos automáticos y verificados de la base de datos y de las aplicaciones.
- Dependencia de correo en un hosting con límites de espacio.
- **[COMPLETAR]** Equipos al final de su vida útil y presupuesto de reposición.

### 2. Propuestas de mejora

- Ambiente de pruebas y despliegue controlado para ProMaNet.
- Completar el inventario de Marketing y el control de gastos por departamento.
- Más avisos automáticos (anticipos, vacaciones, mantenimientos) para reducir seguimiento manual.
- Concluir la migración de base de datos a la nube, si se aprueba.
- **[COMPLETAR]** Adquisición de equipos y repuestos, y plan de mantenimiento 2027.

## VI. Conclusiones

Hemos logrado usar los recursos al alcance para suplir las necesidades de la organización, entre ellas:

- ProMaNet pasó de herramienta de agenda y proyectos a **plataforma de gestión** con permisos, módulos administrativos y comunicación automática.
- Se redujo el trabajo manual en procesos como vacaciones, anticipos, inventarios y tickets de soporte.
- **[COMPLETAR]** Conclusiones de infraestructura, soporte y otras aplicaciones.

## VII. Planificación para el Próximo Año (2027)

- Completar los pendientes de este informe (sección III).
- Ambiente de pruebas, respaldos y despliegue controlado.
- Nuevas funcionalidades de ProMaNet según prioridades de las áreas **[COMPLETAR]**.
- Mantenimiento preventivo programado de equipos y servidores.
- **[COMPLETAR]** Metas de las otras aplicaciones.

Este informe busca proporcionar una visión comprensiva de las actividades realizadas en el área de soporte técnico de sistemas durante el año **2026**. Quedo a disposición para discutir cualquier detalle adicional o proporcionar aclaraciones necesarias.

Agradecemos la oportunidad de servir en su organización.

Atentamente,

**Ing. Santiago Varas Herrera**
Freelance de Soporte Técnico de TI
Overclocking
