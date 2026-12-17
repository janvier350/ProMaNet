---
title: "INFORME ANUAL DE SOPORTE TÉCNICO"
subtitle: "Agosto 2025 – Diciembre 2026"
author: "Santiago Varas Herrera — Overclocking"
date: "[COMPLETAR: fecha de entrega] de diciembre de 2026"
---

> **Cómo leer este borrador.** Sigue la estructura de los informes 2024 y enero–julio 2025. Lo marcado **[COMPLETAR]** o **[CONFIRMAR]** debes aportarlo o validarlo tú. Fuentes usadas: historial de cambios de ProMaNet (mayo–diciembre 2026), reporte de tickets 2026 (enero a 14 de octubre en detalle; totales hasta diciembre), y la documentación de Detallia y Tango. **Aún falta el detalle de agosto–diciembre 2025** (no está en el historial ni en el reporte de tickets enviado) y los tickets del 14 de octubre al 31 de diciembre de 2026.

# Resumen Ejecutivo

**Servicios de Soporte Técnico y Desarrollo IT — Agosto 2025 a Diciembre 2026**
**Responsable:** Ing. Santiago Varas Herrera – Overclocking

Durante el periodo se brindó soporte técnico integral (servidores y nube de respaldo, mantenimiento de equipos, correo, impresión, redes y asesorías) y se desarrollaron y mantuvieron las aplicaciones en producción: **ProMaNet**, **Tango** (control de caja) y **Detallia** (clientes, kits y entregas).

**Principales logros:**

- **Soporte atendido:** en 2026 se registraron **289 tickets**, de los cuales **269 (93 %) quedaron atendidos**; el 76 % fue de prioridad alta. **[COMPLETAR]** cifras de agosto–diciembre 2025.
- **Nube de respaldo propia:** puesta en marcha de **dos servidores Nextcloud nuevos** (oficinas Kennedy 401–403 con 16 TB y oficina Romería con 12 TB) que reemplazan los servidores temporales.
- **ProMaNet** pasó de agenda y proyectos a plataforma de gestión: permisos por rol/departamento/usuario, inventarios, soportes, vacaciones, anticipos, movilización, legal, capacitaciones y tablero «Mi día», con comunicación automática por correo.
- **Tango**: sistema de control de caja con 6 cajas/oficinas, auditoría completa, exportación a Excel/PDF y carga histórica de Romería.
- **Detallia**: sistema de clientes, kits de obsequios, compras, inventario y entregas, en producción con ~317 clientes.
- **Control de versiones y respaldo de las aplicaciones web** en GitHub (mayo 2026).

# Antecedente

En este informe se detallan las actividades y proyectos completados más relevantes, así como los pendientes, en el área de soporte técnico y desarrollo de software del departamento de sistemas durante el periodo **agosto 2025 – diciembre 2026**. Se incluyen los objetivos del informe anterior (enero–julio 2025) —cumplidos y pendientes— y las propuestas para el próximo año.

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

### B. Soporte técnico e infraestructura

**1. Servidores Nextcloud nuevos para las oficinas Kennedy (401–403) y Romería.** Se adquirieron e instalaron dos servidores de nube de respaldo: uno para Kennedy con disco de **16 TB** y otro para Romería con disco de **12 TB**, ambos con Ubuntu Server 24, configuración de red, parámetros de Nextcloud y salida por DMZ para la sincronización con los usuarios. Antes, el respaldo dependía de laptops reutilizadas como servidores temporales (informe 2025); en marzo 2026 uno de ellos falló por daño físico del disco y hubo que recuperar la información montando el disco en Linux y subirla a otra nube para que la usuaria no perdiera acceso.

- Fecha de Inicio: Mayo 2026 (tickets #441 y #442, 14 de mayo)
- Fecha de Finalización: Mayo 2026 (en línea y operativos el 20 de mayo); configuración de carpetas de respaldo en los equipos de los usuarios en junio
- Resultados: respaldos dinámicos por internet con capacidad suficiente, sin depender de equipos improvisados; recuperación de información ante fallas. **[COMPLETAR]** usuarios sincronizados por servidor y capacidad usada. *(Evidencia sugerida: captura del administrador de Nextcloud y foto de los servidores.)*

**2. Recuperación del servidor web de ProMaNet y respaldo de las aplicaciones.** El 31 de marzo el equipo que servía ProMaNet quedó fuera de servicio; se reinstaló el servidor y se levantaron los servicios el mismo día. Desde el 5 de mayo, ProMaNet (JSP) y Tango (PHP) cuentan con **control de versiones y respaldo remoto en GitHub**.

- Fecha de Inicio: Marzo 2026
- Fecha de Finalización: Mayo 2026 (tickets #411 y #433)
- Resultados: servicio restablecido en el día; las aplicaciones en producción tienen copia versionada y se pueden recuperar.

**3. Correo y hosting.** Corrección de rebotes por validación RBL/Spamhaus y listas blancas de dominios de clientes, error por dirección mal escrita en el correo de recepción, y solución para un buzón IMAP de más de 50 GB (descarga y archivo local). En diciembre se identificó un buzón de hosting lleno que rechazaba correos por límite de espacio e inodos.

- Fecha de Inicio: Febrero 2026
- Fecha de Finalización: Diciembre 2026 (tickets #342, #449, #508, #546)
- Resultados: entrega de correos restablecida y sistema de avisos de ProMaNet que ya tolera direcciones inválidas.

**4. Respaldos de equipos y traspaso de información.** Respaldo total de equipos de personal que sale de la empresa y entrega de la información en disco externo; asignación de discos de respaldo a usuarios con poco espacio.

- Fecha de Inicio: Febrero 2026
- Fecha de Finalización: Mayo 2026 (tickets #333, #392, #440, #444)
- Resultados: continuidad de la información de la empresa ante cambios de personal.

**5. Redes, biométricos, cámaras e impresión en oficinas.** Atención de la oficina Romería (internet intermitente por conflicto de IP fija, biométrico, cámaras, impresoras y copiadora con tóner remoto) y de las oficinas Kennedy.

- Fecha de Inicio: Febrero 2026
- Fecha de Finalización: Septiembre 2026 (tickets #344, #430, #463, #498, #507, #516, #527)
- Resultados: servicio estable en las tres oficinas. **[COMPLETAR]** LAN/Wi‑Fi nuevos, si los hubo.

**6. Soporte a usuarios y mantenimiento de equipos.** Instalación y reparación de software, impresoras, asignación y reposición de computadoras, reacondicionamiento y mantenimiento preventivo (ahora con seguimiento en ProMaNet). Ver cifras en la sección «Soporte en cifras».

- Fecha de Inicio: Enero 2026 (continuo)
- Fecha de Finalización: Diciembre 2026
- Resultados: 269 tickets atendidos en 2026.

**7. [COMPLETAR]** Otras actividades: sitios web (buadnet.com.ec y otros), asesorías, LAN/Wi‑Fi, compras de equipos, **agosto–diciembre 2025**.

### C. Otras aplicaciones

#### Tango — Control de Caja

Sistema web de control de caja chica y flujo de caja para recepción, administración y gerencia: registro, aprobación y reporte de ingresos y gastos de efectivo por caja/oficina, en reemplazo del control manual en Excel. Opera en `buadnet.com.ec/Tango` (PHP 8 y MySQL en hosting cPanel) con despliegue automático desde GitHub. La aplicación ya operaba antes (como «Flujo_caja») y se renombró a Tango hacia junio 2026.

| Iniciativa (meses) | Qué se hizo | Resultado |
|---|---|---|
| Base del año y tablero · May–Jun | Inicio con tarjetas por caja y «Suma Oficinas», dashboard con gráficos, cambio de contraseña, filtros e Información Financiera; marca «Tango» | Visión consolidada del efectivo por caja |
| Uso desde el teléfono · Jul | Movimientos y menú adaptados a celular | Operación desde dispositivos móviles |
| Caja Mensajería independiente · Ago | Caja con formulario simplificado que no suma al total | Control propio sin afectar saldos |
| Reportes PDF · Ago | Reporte imprimible por caja con filtros y firmas | Respaldo impreso y firmable |
| Estabilidad y rendimiento · Ago–Sep | Se resolvieron los cortes intermitentes y se aceleró la carga | Sitio estable y más rápido |
| Exportación a Excel · Sep | Exporta movimientos con filtros; Administración exporta todas las cajas | Análisis sin trabajo manual |
| Secuencia por caja · Sep | Numeración continua sin saltos | Cuadre más fácil |
| Registro de auditoría · Sep–Oct | Bitácora de acciones con dispositivo, SO, IP y ubicación | Trazabilidad y control interno |
| Integridad de datos · Oct | Sin borrado físico (todo por anulación); limpieza de beneficiarios duplicados | Datos confiables |
| Cajas y usuarios flexibles · Oct–Nov | Crear cajas desde el panel, multi-caja por usuario, usuario activo/inactivo | Operación flexible |
| Carga histórica Caja ROMERÍA · Oct | 228 movimientos de 2026 y saldo de apertura, con proceso de prueba y confirmación | Nueva caja con historial y saldo correcto ($975.49) |
| Filtro por secuencia · Dic | Consultar e imprimir un rango exacto de secuencias | Impresión de tramos específicos |
| Documentación técnica · Dic | Diagrama entidad-relación y scripts SQL | Mantenibilidad |

**Cifras:** 45 cambios entregados (mayo–diciembre), 89 despliegues automáticos, ~60 pantallas, ~16 tablas, 8 usuarios y 6 cajas/oficinas (401, 403, Administración, admin-oficina, Mensajería y Romería). Versión adoptada: v2026.12.

#### Detallia

Sistema interno de **Buadnet** para gestionar clientes corporativos, kits de obsequios, compras a proveedores, inventario, entregas y rutas, que reemplaza el manejo disperso en hojas de cálculo. Opera en `buadnet.com.ec/Detallia` (PHP y MySQL/MariaDB sobre el hosting cPanel del cliente; plantilla Minia). Desarrollo iniciado en **julio 2026**; roles Administrador, Jefe y Asistente.

- **Accesos y seguridad:** usuarios, roles, permisos y bitácora de auditoría (usuario, dispositivo e IP).
- **Clientes:** filtros múltiples, importación desde Excel, validación de contactos, dashboard y buscador de contactos.
- **Catálogo, compras y cotizaciones:** marcas, artículos con imagen y SKU, proveedores, facturas de compra e historial de precios.
- **Kits y presupuesto de kits:** armado de kits, simulador de costos por tipo de cliente y marca, conversión de presupuesto a kit y matriz marca × clasificación.
- **Inventario, entregas, rutas y devoluciones:** movimientos ligados a compras y entregas, hoja de ruta en PDF/Excel, tarjetas imprimibles y papelera de recuperación.

**Cifras:** ~317 clientes, 1.799 registros de auditoría, 41 pantallas administrativas, 32 tablas, 43 scripts de migración y 136 cambios en 2026.

**[COMPLETAR]** Otras aplicaciones del periodo (GastReport, TODO_ZEN, páginas web) si hubo trabajo.

### D. Soporte en cifras (tickets de ProMaNet, 2026)

*Totales de enero a diciembre (corte: 17 de diciembre). Fuente: reporte de tickets.*

| Mes | Enero | Feb | Mar | Abr | May | Jun | Jul | Ago | Sep | Oct | Nov | Dic* |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tickets | 2 | 29 | 60 | 18 | 19 | 21 | 28 | 25 | 22 | 34 | 28 | 3 |

**Total 2026: 289 tickets** — atendidos 269 (93 %), en progreso 9, pendientes 3, cancelados por el usuario 8.

| Prioridad | Tickets |
|---|---|
| Alta | 221 (76 %) |
| Media | 45 (16 %) |
| Baja | 23 (8 %) |

| Departamento solicitante | Tickets |
|---|---|
| Administración (incluye Administración Norte) | 90 |
| Impuestos (incluye Magisterio) | 73 |
| Contabilidad | 38 |
| Tecnología | 36 |
| Legal | 25 |
| Marketing | 15 |
| Auditoría | 8 |
| Outsourcing | 4 |

**Tipos de solicitud** (clasificación aproximada por palabras clave sobre los 247 tickets con detalle, de enero a octubre; **[CONFIRMAR]**):

| Tipo | Aprox. |
|---|---|
| Requerimientos de desarrollo y mejoras de aplicaciones (ProMaNet, Tango) | 32 % |
| Equipos de cómputo (hardware, mantenimiento, asignación) | 14 % |
| Instalación y soporte de software | 12 % |
| Correo electrónico | 11 % |
| Impresoras, escáneres y copiadoras | 10 % |
| Respaldos, nube y servidores | 7 % |
| Biométrico, cámaras y otros dispositivos | 4 % |
| Red, internet y Wi‑Fi / cuentas y accesos | 4 % |
| Otros | 6 % |

**Atendidos por:** Javier Varas Herrera (39 tickets) y Christian Paul Varas Herrera (26); 224 tickets no tienen técnico asignado en el sistema porque la asignación se empezó a registrar después **[CONFIRMAR]**.

**Tiempos:** el promedio de horas hasta el reporte técnico bajó de más de 300 h en marzo–julio (algunos tickets quedaron abiertos mucho tiempo) a 56–154 h entre junio y diciembre, con 94 h en noviembre. **[CONFIRMAR]** si se presenta esta métrica, porque incluye tickets cerrados tarde.

## II. Objetivos del informe anterior (enero–julio 2025)

### Cumplidos

| Objetivo planteado | Estado |
|---|---|
| Terminar el módulo de Inventario de suministros (ProMaNet) | **Cumplido** (jun–oct 2026) **[CONFIRMAR]** |
| Plan de contingencia de respaldos con servidores temporales (Nextcloud) | **Superado**: servidores Nextcloud definitivos para Kennedy y Romería (mayo 2026) |
| Terminar de desarrollar funcionalidades de gestión administrativa y de proyectos | Cumplido en gran parte: vacaciones, anticipos, movilización, legal, capacitaciones; además Tango y Detallia |
| Manual de procedimientos y aceptación de datos personales | Parcial: aviso LOPDP en el inicio de sesión de ProMaNet (jun 2026) **[CONFIRMAR manual y aceptación]** |

### Pendientes del informe anterior **[CONFIRMAR avance %]**

1. Inventario para Marketing — avance en 2025: 30 %. Hoy: **[CONFIRMAR]**.
2. Configurar en oficina Romería los usuarios de Auditoría y Administración — avance en 2025: 80 %. Hoy: en gran parte resuelto (caja Romería en Tango, anticipos y suministros para Romería y servidor Nextcloud propio) **[CONFIRMAR]**.
3. Habilitar plataforma de correos masivos para promocionales — **[CONFIRMAR]**.
4. Nuevos requerimientos del SRI en GastReport — **[CONFIRMAR]**.

## III. Actividades y Proyectos Pendientes

1. **Respaldos automáticos y verificados** de las bases de datos de Tango y Detallia (hoy sin respaldo automático) y de ProMaNet. Avance: **[CONFIRMAR]**.
2. **Tango:** columna de ubicación (geo-IP) en auditoría (~90 %); filtro por secuencia en Excel y validación (0 %); depuración de catálogos obsoletos (0 %).
3. **Detallia:** ambiente de pruebas separado y migraciones automatizadas (hoy manuales en phpMyAdmin).
4. **ProMaNet:** recordatorios de anticipos (confirmación, aviso de pago, cierre de plazo); mover series completas en la Agenda legal; cancelar vacaciones ya aprobadas con flujo de aprobación; estado de la migración a la nube **[CONFIRMAR]**.
5. **[COMPLETAR]** Pendientes de infraestructura y de otras aplicaciones.

## IV. Desafíos y Soluciones

### 1. Desafíos encarados

- **Falla física de un servidor de respaldo temporal** (marzo): se recuperó la información montando el disco en Linux y se reemplazó la solución por servidores definitivos.
- **Caída del servidor web de ProMaNet** (31 de marzo): reinstalación y levantamiento de servicios el mismo día; después se implantó respaldo y control de versiones en GitHub.
- **Caídas intermitentes de Tango:** conexión a la base por el dominio público, límite bajo de procesos del hosting (6) y salida de texto antes de redirecciones; resuelto con conexión interna y optimización.
- **Despliegue detenido de Tango** por cambio de credenciales FTP del hosting; detectado en GitHub Actions y resuelto.
- **Carga histórica de Romería:** el Excel traía una fila «Total» que duplicaba sumas; se filtró y se agregó un proceso en dos pasos (prueba y confirmación).
- **Correo:** rebotes por reglas RBL, direcciones inválidas que bloqueaban envíos masivos y un buzón de hosting lleno (límite de espacio e inodos).
- **Compatibilidad** con la versión de Oracle en producción (sin funciones modernas de paginación) y control de acceso heredado por cargo, sustituido por permisos.
- **[COMPLETAR]** Cortes eléctricos, robos de equipos u otros retos de 2025–2026.

## V. Mejoras Propuestas

### 1. Áreas de mejora identificadas

- **Respaldos automáticos y verificados** de las bases de datos de las tres aplicaciones (prioridad alta; hoy Tango y Detallia no los tienen).
- **Ambiente de pruebas** separado de producción: hoy los cambios se validan sobre datos reales.
- **Monitoreo y alertas** del sitio y del despliegue.
- **Gestión segura de credenciales** y migración de contraseñas heredadas a cifrado.
- **Pruebas automatizadas** de los flujos críticos y migraciones controladas.
- Equipos al final de su vida útil y reposición **[COMPLETAR]**.

### 2. Propuestas de mejora

- Programar respaldos diarios de las bases de datos y guardar una copia fuera del servidor.
- Crear un ambiente de pruebas para ProMaNet, Tango y Detallia.
- Alertas automáticas de caída del sitio y de fallos de despliegue.
- Changelog y versionado legibles para gerencia.
- Completar el inventario de Marketing y más avisos automáticos en ProMaNet.
- Concluir, si se aprueba, la migración de ProMaNet a base de datos en la nube.
- **[COMPLETAR]** Adquisición de equipos y repuestos y plan de mantenimiento 2027.

## VI. Conclusiones

Hemos logrado usar los recursos al alcance para suplir las necesidades de la organización, entre ellas:

- Una **nube de respaldo propia** y operativa en las oficinas Kennedy y Romería.
- **Tres aplicaciones en producción** (ProMaNet, Tango y Detallia) que reemplazan controles manuales en hojas de cálculo y dejan trazabilidad.
- **93 % de los tickets de 2026 atendidos**, con apoyo de un sistema de seguimiento propio.
- Aplicaciones respaldadas en control de versiones, con despliegue automatizado en Tango.
- **[COMPLETAR]** Conclusiones de infraestructura y del periodo agosto–diciembre 2025.

## VII. Planificación para el Próximo Año (2027)

- Implantar **respaldos automáticos** de bases de datos y probar su restauración.
- Ambiente de pruebas, monitoreo y alertas para las aplicaciones.
- Completar los pendientes de este informe (sección III).
- Nuevas funcionalidades de ProMaNet, Tango y Detallia según prioridades de las áreas **[COMPLETAR]**.
- Mantenimiento preventivo programado de equipos y servidores.
- **[COMPLETAR]** Metas de infraestructura y de otras aplicaciones.

Este informe busca proporcionar una visión comprensiva de las actividades realizadas en el área de soporte técnico de sistemas durante el periodo **agosto 2025 – diciembre 2026**. Quedo a disposición para discutir cualquier detalle adicional o proporcionar aclaraciones necesarias.

Agradecemos la oportunidad de servir en su organización.

Atentamente,

**Ing. Santiago Varas Herrera**
Freelance de Soporte Técnico de TI
Overclocking

# Anexo A — Diagrama Entidad-Relación de Tango

![Modelo de datos de Tango (esquema a diciembre 2026)](img/der_tango.png)

# Anexo B — Diagrama Entidad-Relación de Detallia

![Modelo de datos de Detallia](img/der_detallia.png){ width=60% }
