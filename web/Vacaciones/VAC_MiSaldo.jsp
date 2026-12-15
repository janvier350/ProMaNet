<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="VACACIONES.VAC_CalculoSaldo"%>
<%!
    // Formatea un double a "X.XX" para mostrar dias equivalentes.
    private static String fmt2(double v) { return String.format(java.util.Locale.US, "%.2f", v); }
%>
<%
    String cargo     = (String) session.getAttribute("cargo");
    String nombre    = (String) session.getAttribute("nombre");
    String apellidos = (String) session.getAttribute("apellidos");
    String compania  = (String) session.getAttribute("compania");

    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("../sesionExpirada.jsp"); return;
    } else if (session.isNew()) {
        response.sendRedirect("../sesionExpirada.jsp"); return;
    }
    if (!COMUN.PermisoHelper.tiene(session, "VACACIONES_SOLICITAR")) {
        response.sendRedirect("../sesionInvalida.jsp"); return;
    }

    int idUsuarioSesion = -1;
    try { idUsuarioSesion = Integer.parseInt(((String) session.getAttribute("cod")).trim()); } catch (Exception ignore) {}

    VAC_CalculoSaldo.Saldo saldo = new VAC_CalculoSaldo.Saldo();
    try (Connection cn = Servlets.Conexion.getConnection()) {
        if (cn != null) saldo = VAC_CalculoSaldo.calcular(cn, idUsuarioSesion);
    } catch (Exception ex) { ex.printStackTrace(); }

    // Ser jefe directo de alguien es un dato (no un permiso): se muestra
    // el enlace de Aprobaciones solo si hoy tiene gente a cargo.
    boolean esJefeDirecto = false;
    try (Connection cnJefe = Servlets.Conexion.getConnection()) {
        if (cnJefe != null) {
            try (PreparedStatement stJefe = cnJefe.prepareStatement(
                    "SELECT COUNT(*) FROM VAC_CONFIG_USUARIO WHERE ID_JEFE_DIRECTO = ?")) {
                stJefe.setInt(1, idUsuarioSesion);
                try (ResultSet rsJefe = stJefe.executeQuery()) {
                    if (rsJefe.next()) esJefeDirecto = rsJefe.getInt(1) > 0;
                }
            }
        }
    } catch (Exception exJefe) { exJefe.printStackTrace(); }

    // Vacaciones ya gozadas registradas por Administracion/RRHH (ajustes
    // historicos). Solo lectura: el empleado ve lo que se le cargo y quien/cuando.
    java.util.List<String[]> gozadas = new java.util.ArrayList<>();
    double totalGozadas = 0;
    try (Connection cnGoz = Servlets.Conexion.getConnection()) {
        if (cnGoz != null) {
            try (PreparedStatement stGoz = cnGoz.prepareStatement(
                    "SELECT a.NUM_PERIODO, a.DIAS_GOZADOS, TO_CHAR(a.FECHA_DESDE,'DD/MM/YYYY'), " +
                    "TO_CHAR(a.FECHA_HASTA,'DD/MM/YYYY'), a.OBSERVACIONES, " +
                    "TO_CHAR(a.FECHA_REGISTRO,'DD/MM/YYYY'), r.NOMBRE||' '||r.APELLIDOS " +
                    "FROM VAC_HISTORICO_AJUSTE a LEFT JOIN USUARIO r ON r.IDUSUARIO = a.ID_USUARIO_REGISTRA " +
                    "WHERE a.ID_USUARIO = ? ORDER BY a.NUM_PERIODO, a.FECHA_DESDE, a.FECHA_REGISTRO")) {
                stGoz.setInt(1, idUsuarioSesion);
                try (ResultSet rsGoz = stGoz.executeQuery()) {
                    while (rsGoz.next()) {
                        gozadas.add(new String[]{rsGoz.getString(1), rsGoz.getString(2), rsGoz.getString(3),
                            rsGoz.getString(4), rsGoz.getString(5), rsGoz.getString(6), rsGoz.getString(7)});
                        totalGozadas += rsGoz.getDouble(2);
                    }
                }
            }
        }
    } catch (Exception exGoz) { exGoz.printStackTrace(); }

    // Permisos por horas registrados por Talento Humano (VAC_PERMISO). Solo lectura.
    // Si la tabla aun no existe, la seccion simplemente queda vacia.
    java.util.List<String[]> permisosMios = new java.util.ArrayList<>();
    double totalHorasPermisos = 0, totalDiasPermisos = 0;
    try (Connection cnPerm = Servlets.Conexion.getConnection()) {
        if (cnPerm != null) {
            try (PreparedStatement stPerm = cnPerm.prepareStatement(
                    "SELECT TO_CHAR(FECHA,'DD/MM/YYYY'), FECHA, HORAS, MOTIVO, DETALLE, DESCARGA_VACACIONES, NVL(DIAS_DESCARGADOS,0) " +
                    "FROM VAC_PERMISO WHERE ID_USUARIO = ? ORDER BY FECHA DESC, ID_PERMISO DESC")) {
                stPerm.setInt(1, idUsuarioSesion);
                try (ResultSet rsPerm = stPerm.executeQuery()) {
                    java.text.SimpleDateFormat sdfDia = new java.text.SimpleDateFormat("EEEE", new java.util.Locale("es", "EC"));
                    while (rsPerm.next()) {
                        String dia = sdfDia.format(rsPerm.getDate(2));
                        permisosMios.add(new String[]{rsPerm.getString(1), dia, rsPerm.getString(3), rsPerm.getString(4),
                            rsPerm.getString(5), rsPerm.getString(6), rsPerm.getString(7)});
                        totalHorasPermisos += rsPerm.getDouble(3);
                        if ("S".equals(rsPerm.getString(6))) totalDiasPermisos += rsPerm.getDouble(7);
                    }
                }
            }
        }
    } catch (Exception exPerm) { /* sin tabla de permisos todavia */ }

    // Ventana abierta por Administracion para registrar vacaciones ya
    // gozadas (fechas pasadas). null = modo normal.
    String retroLimite = null;
    try (Connection cnRetro = Servlets.Conexion.getConnection()) {
        if (cnRetro != null) {
            java.sql.Date lim = VACACIONES.VAC_RetroHelper.fechaLimiteVigente(cnRetro, VACACIONES.VAC_Alcance.grupoDe(cnRetro, idUsuarioSesion));
            if (lim != null) retroLimite = new java.text.SimpleDateFormat("dd/MM/yyyy").format(lim);
        }
    } catch (Exception exRetro) { exRetro.printStackTrace(); }

    String msj = request.getParameter("msj");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <link rel="apple-touch-icon" sizes="76x76" href="../assets/img/apple-icon.png">
    <link rel="icon" type="image/png" href="../assets/img/favicon.png">
    <title>ProMaNet - Mis Vacaciones</title>
    <link href="https://fonts.googleapis.com/css?family=Open+Sans:300,400,600,700" rel="stylesheet" />
    <link href="../assets/css/nucleo-icons.css" rel="stylesheet" />
    <link href="../assets/css/nucleo-svg.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.min.css">
    <link id="pagestyle" href="../assets/css/argon-dashboard.css?v=2.0.4" rel="stylesheet" />
    <link rel="stylesheet" href="../assets/css/custom-sidenav-toggle.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
</head>
<body class="g-sidenav-show bg-gray-100">
<div class="min-height-300 bg-primary position-absolute w-100"></div>
<aside class="sidenav bg-white navbar navbar-vertical navbar-expand-xs border-0 border-radius-xl my-3 fixed-start ms-4" id="sidenav-main">
    <div class="sidenav-header">
        <i class="fas fa-times p-3 cursor-pointer text-secondary opacity-5 position-absolute end-0 top-0 d-none d-xl-none" aria-hidden="true" id="iconSidenav"></i>
        <a class="navbar-brand m-0" href="../Proyectos/PRO_Dashboard.jsp">
            <img src="../assets/img/promanetlogo.png" class="navbar-brand-img h-100" alt="main_logo">
            <span class="ms-1 font-weight-bold">ProMaNet</span>
        </a>
    </div>
    <hr class="horizontal dark mt-0">
    <div class="collapse navbar-collapse w-auto" id="sidenav-collapse-main">
        <ul class="navbar-nav">
            <li class="nav-item">
                <a class="nav-link " href="../Proyectos/PRO_Dashboard.jsp">
                    <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                        <i class="ni ni-tv-2 text-primary text-sm opacity-10"></i>
                    </div>
                    <span class="nav-link-text ms-1">Dashboard</span>
                </a>
            </li>
            <% if (esJefeDirecto) { %>
            <li class="nav-item">
                <a class="nav-link " href="VAC_MiPanel.jsp">
                    <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                        <i class="ni ni-umbrella-13 text-warning text-sm opacity-10"></i>
                    </div>
                    <span class="nav-link-text ms-1">Vacaciones</span>
                </a>
            </li>
            <% } %>
            <li class="nav-item">
                <a class="nav-link active" href="VAC_MiSaldo.jsp">
                    <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                        <i class="ni ni-umbrella-13 text-warning text-sm opacity-10"></i>
                    </div>
                    <span class="nav-link-text ms-1"><%=esJefeDirecto ? "Mi Saldo" : "Mis Vacaciones"%></span>
                </a>
            </li>
            <% if (esJefeDirecto) { %>
            <li class="nav-item">
                <a class="nav-link " href="VAC_AprobacionesJefe.jsp">
                    <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                        <i class="ni ni-check-bold text-info text-sm opacity-10"></i>
                    </div>
                    <span class="nav-link-text ms-1">Aprobaciones</span>
                </a>
            </li>
            <% } %>
            <li class="nav-item">
                <a class="nav-link " href="../Manuales/MAN_Vacaciones.jsp">
                    <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                        <i class="ni ni-books text-success text-sm opacity-10"></i>
                    </div>
                    <span class="nav-link-text ms-1">Manual de uso</span>
                </a>
            </li>
            <li class="nav-item mt-3">
                <h6 class="ps-4 ms-2 text-uppercase text-xs font-weight-bolder opacity-6">Panel de control</h6>
            </li>
            <li class="nav-item">
                <a class="nav-link " href="../Proyectos/Perfil.jsp">
                    <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                        <i class="ni ni-single-02 text-dark text-sm opacity-10"></i>
                    </div>
                    <span class="nav-link-text ms-1">Perfil</span>
                </a>
            </li>
        </ul>
    </div>
    <div class="sidenav-footer mx-3">
        <div class="card card-plain shadow-none" id="sidenavCard">
            <img class="w-50 mx-auto" src="../assets/img/illustrations/icon-documentation.svg" alt="sidebar_illustration">
            <div class="card-body text-center p-3 w-100 pt-0">
                <div class="docs-info">
                    <h6 class="mb-0">Necesitas ayuda?</h6>
                    <p class="text-xs font-weight-bold mb-0">Visita nuestro Tutorial</p>
                </div>
            </div>
        </div>
        <a href="../cerrar.jsp" class="btn btn-dark btn-sm w-100 mb-3">Cerrar Sesi&oacute;n</a>
    </div>
</aside>

<main class="main-content position-relative border-radius-lg">
    <nav class="navbar navbar-main navbar-expand-lg px-0 mx-4 shadow-none border-radius-xl" id="navbarBlur" data-scroll="false">
        <div class="container-fluid py-1 px-3">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb bg-transparent mb-0 pb-0 pt-1 px-0 me-sm-6 me-5">
                    <li class="breadcrumb-item text-sm"><a class="opacity-5 text-white" href="../Proyectos/PRO_Dashboard.jsp">Menu</a></li>
                    <% if (esJefeDirecto) { %>
                    <li class="breadcrumb-item text-sm"><a class="opacity-5 text-white" href="VAC_MiPanel.jsp">Vacaciones</a></li>
                    <% } %>
                    <li class="breadcrumb-item text-sm text-white active" aria-current="page">Mis Vacaciones</li>
                </ol>
                <h6 class="font-weight-bolder text-white mb-0">Mis Vacaciones</h6>
            </nav>
            <div class="collapse navbar-collapse mt-sm-0 mt-2 me-md-0 me-sm-4" id="navbar">
                <div class="ms-md-auto pe-md-3 d-flex align-items-center">
                    <div class="input-group">
                        <span class="text-body text-white-50"><i class="fas fa-home"></i> <%=compania%></span>
                    </div>
                </div>
                <ul class="navbar-nav justify-content-end">
                    <li class="nav-item d-flex align-items-center">
                        <span class="nav-link text-white font-weight-bold px-0">
                            <i class="fa fa-user me-sm-1"></i>
                            <span class="d-sm-inline d-none"><b><%=nombre%> <%=apellidos%></b></span>
                        </span>
                    </li>
                    <li class="nav-item ps-3 d-flex align-items-center">
                        <a href="javascript:;" class="nav-link text-white p-0" id="iconNavbarSidenav">
                            <div class="sidenav-toggler-inner">
                                <i class="sidenav-toggler-line bg-white"></i>
                                <i class="sidenav-toggler-line bg-white"></i>
                                <i class="sidenav-toggler-line bg-white"></i>
                            </div>
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container-fluid py-4">
        <% if (msj != null) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <%=msj%>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
        <% } %>
        <% if (error != null) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <%=error%>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
        <% } %>

        <%
            // Paso de la guia en el que va el usuario segun su solicitud mas reciente en curso.
            int _pasoActivo = 1;
            try (Connection cnPaso = Servlets.Conexion.getConnection()) {
                if (cnPaso != null) {
                    try (PreparedStatement stPaso = cnPaso.prepareStatement(
                            "SELECT ESTADO FROM (SELECT ESTADO FROM VAC_SOLICITUD WHERE ID_USUARIO = ? " +
                            "AND ESTADO IN ('PENDIENTE_JEFE','PENDIENTE_ADMIN','APROBADO') ORDER BY FECHA_SOLICITUD DESC) WHERE ROWNUM = 1")) {
                        stPaso.setInt(1, idUsuarioSesion);
                        try (ResultSet rsPaso = stPaso.executeQuery()) {
                            if (rsPaso.next()) {
                                String ep = rsPaso.getString(1);
                                _pasoActivo = "PENDIENTE_JEFE".equals(ep) ? 3 : ("PENDIENTE_ADMIN".equals(ep) ? 4 : 5);
                            } else {
                                _pasoActivo = saldo.totalDisponible > 0 ? 2 : 1;
                            }
                        }
                    }
                }
            } catch (Exception exPaso) { exPaso.printStackTrace(); }
            request.setAttribute("guiaActivo", Integer.valueOf(_pasoActivo));
            request.setAttribute("guiaManualUrl", "../Manuales/MAN_Vacaciones.jsp");
        %>
        <%@ include file="/_guias/guia_vacaciones.jspf" %>

        <% if (!saldo.configurado) { %>
        <div class="alert alert-warning">
            <i class="fa fa-exclamation-triangle me-2"></i>
            Todavia no tienes tu fecha de ingreso configurada en el sistema. Contacta al gestor de vacaciones de tu oficina
            para que la carguen y puedas ver tu saldo de vacaciones.
        </div>
        <% } else { %>

        <div class="row">
            <div class="col-md-4 mb-4">
                <div class="card">
                    <div class="card-body">
                        <p class="text-sm mb-1 text-uppercase font-weight-bold">Fecha de ingreso</p>
                        <h4 class="mb-0"><%=new java.text.SimpleDateFormat("dd/MM/yyyy").format(saldo.fechaIngreso)%></h4>
                        <p class="text-xs text-secondary mb-0">Antiguedad: <%=String.format("%.1f años", saldo.antiguedadAnios)%></p>
                    </div>
                </div>
            </div>
            <div class="col-md-4 mb-4">
                <div class="card <%= saldo.saldoNeto < 0 ? "bg-gradient-warning" : "bg-gradient-success" %>">
                    <div class="card-body">
                        <p class="text-sm mb-1 text-uppercase font-weight-bold text-white">Dias disponibles</p>
                        <h4 class="mb-0 text-white"><%=fmt2(saldo.saldoNeto)%> dias</h4>
                        <% if (saldo.periodos.isEmpty()) { %>
                        <p class="text-xs text-white mb-0">Aun no cumples 1 año de trabajo</p>
                        <% } else { %>
                        <p class="text-xs text-white mb-0"><%=saldo.periodos.size()%> periodo(s) cumplido(s)</p>
                        <% } %>
                        <% if (saldo.diasAdelantados > 0) { %>
                        <p class="text-xs text-white mb-0">Incluye <%=fmt2(saldo.diasAdelantados)%> dias adelantados (periodo <%=saldo.periodoAdelanto.numero%>)</p>
                        <% } %>
                        <% if (saldo.enCurso != null) { VAC_CalculoSaldo.Periodo pc = saldo.enCurso; %>
                        <hr class="horizontal light my-2">
                        <p class="text-xs text-white mb-1">Ganado a hoy (proporcional): <b><%=fmt2(saldo.proporcionalGanado)%></b> de <%=pc.diasAcumulados%> dias &middot; periodo <%=pc.numero%></p>
                        <div class="progress" style="height:6px;"><div class="progress-bar bg-white" style="width:<%=String.format(java.util.Locale.US, "%.1f", saldo.pctAvance)%>%;"></div></div>
                        <p class="text-xxs text-white mb-0 mt-1" style="opacity:.85;">Referencia: se puede tomar al cumplir el a&ntilde;o (<%=new java.text.SimpleDateFormat("dd/MM/yyyy").format(new java.util.Date(pc.hasta.getTime() + 86400000L))%>); antes, solo como adelanto acordado.</p>
                        <% } %>
                    </div>
                </div>
            </div>
            <div class="col-md-4 mb-4">
                <div class="card">
                    <div class="card-body">
                        <p class="text-sm mb-1 text-uppercase font-weight-bold">Solicitar vacaciones</p>
                        <button type="button" class="btn btn-outline-primary btn-sm mb-0" data-bs-toggle="modal" data-bs-target="#modalSolicitar">
                            <i class="fa fa-plus me-1"></i> Nueva solicitud
                        </button>
                        <% if (retroLimite != null) { %>
                        <p class="text-xs text-info mb-0 mt-1"><i class="fa fa-history me-1"></i>Habilitado registrar vacaciones ya gozadas hasta el <%=retroLimite%>.</p>
                        <% } %>
                        <% if (saldo.totalDisponible <= 0) { %>
                        <p class="text-xs text-muted mb-0 mt-1">No tienes dias disponibles -- si es un adelanto acordado con Administracion, marca "solicitud anticipada" al solicitar.</p>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-12">
                <div class="card mb-4">
                    <div class="card-header pb-0">
                        <h6>Detalle por periodo</h6>
                    </div>
                    <div class="card-body px-0 pt-0 pb-2">
                        <div class="table-responsive p-3">
                            <table class="table align-items-center mb-0">
                                <thead>
                                    <tr>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">#</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Desde</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Hasta</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Acumulados</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Gozados</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Disponibles</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (saldo.periodos.isEmpty() && saldo.periodoAdelanto == null) { %>
                                    <tr><td colspan="6" class="text-center text-muted py-4">Sin periodos acumulados todavia.</td></tr>
                                    <% } %>
                                    <% for (VAC_CalculoSaldo.Periodo p : saldo.periodos) { %>
                                    <tr>
                                        <td class="text-center"><p class="text-xs font-weight-bold mb-0"><%=p.numero%></p></td>
                                        <td><p class="text-xs mb-0"><%=new java.text.SimpleDateFormat("dd/MM/yyyy").format(p.desde)%></p></td>
                                        <td><p class="text-xs mb-0"><%=new java.text.SimpleDateFormat("dd/MM/yyyy").format(p.hasta)%></p></td>
                                        <td class="text-center"><p class="text-xs mb-0"><%=p.diasAcumulados%></p></td>
                                        <td class="text-center"><p class="text-xs mb-0"><%=fmt2(p.diasConsumidos)%></p></td>
                                        <td class="text-center">
                                            <span class="badge badge-sm <%=p.diasDisponibles > 0 ? "bg-gradient-success" : "bg-gradient-secondary"%>"><%=fmt2(p.diasDisponibles)%></span>
                                        </td>
                                    </tr>
                                    <% } %>
                                    <% if (saldo.periodoAdelanto != null) { VAC_CalculoSaldo.Periodo pa = saldo.periodoAdelanto; %>
                                    <tr>
                                        <td class="text-center"><p class="text-xs font-weight-bold mb-0"><%=pa.numero%></p>
                                            <span class="badge badge-sm bg-gradient-warning" title="Periodo todavia no cumplido: estos dias se adelantaron y se descuentan de los que ganara">Adelanto</span></td>
                                        <td><p class="text-xs mb-0"><%=new java.text.SimpleDateFormat("dd/MM/yyyy").format(pa.desde)%></p></td>
                                        <td><p class="text-xs mb-0"><%=new java.text.SimpleDateFormat("dd/MM/yyyy").format(pa.hasta)%></p></td>
                                        <td class="text-center"><p class="text-xs text-muted mb-0">(<%=pa.diasAcumulados%> al cumplirse)</p></td>
                                        <td class="text-center"><p class="text-xs mb-0"><%=fmt2(pa.diasConsumidos)%></p></td>
                                        <td class="text-center"><span class="badge badge-sm bg-gradient-warning">-<%=fmt2(pa.diasConsumidos)%></span></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-12">
                <div class="card mb-4">
                    <div class="card-header pb-0">
                        <h6 class="mb-0">Vacaciones gozadas registradas por Administracion</h6>
                        <p class="text-xs text-secondary mb-0">Dias ya tomados que tu gestor de vacaciones cargo a tu historial. Se descuentan de tu saldo.
                            Si algo no coincide con tus registros, comunicate con tu gestor de vacaciones.</p>
                    </div>
                    <div class="card-body px-0 pt-0 pb-2">
                        <div class="table-responsive p-3">
                            <table class="table align-items-center mb-0">
                                <thead>
                                    <tr>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Periodo</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Dias</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Desde</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Hasta</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Observaciones</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Registrado</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (gozadas.isEmpty()) { %>
                                    <tr><td colspan="6" class="text-center text-muted py-4">Aun no tienes vacaciones gozadas registradas.</td></tr>
                                    <% } %>
                                    <% for (String[] g : gozadas) { %>
                                    <tr>
                                        <td class="text-center"><p class="text-xs mb-0"><%=g[0]%></p></td>
                                        <td class="text-center"><p class="text-xs font-weight-bold mb-0"><%=fmt2(Double.parseDouble(g[1]))%></p></td>
                                        <td><p class="text-xs mb-0"><%=g[2] != null ? g[2] : "-"%></p></td>
                                        <td><p class="text-xs mb-0"><%=g[3] != null ? g[3] : "-"%></p></td>
                                        <td><p class="text-xs mb-0"><%=g[4] != null ? g[4].replace("&","&amp;").replace("<","&lt;").replace(">","&gt;") : "-"%></p></td>
                                        <td><p class="text-xs mb-0"><%=g[5] != null ? g[5] : "-"%><%= g[6] != null ? " &middot; " + g[6].replace("&","&amp;").replace("<","&lt;") : "" %></p></td>
                                    </tr>
                                    <% } %>
                                    <% if (!gozadas.isEmpty()) { %>
                                    <tr>
                                        <td class="text-end"><p class="text-xs font-weight-bold mb-0">Total</p></td>
                                        <td class="text-center"><p class="text-xs font-weight-bold mb-0"><%=fmt2(totalGozadas)%></p></td>
                                        <td colspan="4"></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-12">
                <div class="card mb-4">
                    <div class="card-header pb-0 d-flex justify-content-between align-items-start flex-wrap">
                        <div>
                            <h6 class="mb-0">Permisos solicitados</h6>
                            <p class="text-xs text-secondary mb-0">Permisos por horas que tu gestor de vacaciones registro a tu nombre. Un permiso <b>personal de 8 horas</b>
                                se descuenta de tus vacaciones (1 dia = <%=fmt2(VACACIONES.VAC_CalculoDias.equivalentes(1).doubleValue())%>); los de menos horas, salud, estudio u otros <b>no</b> descuentan.</p>
                        </div>
                        <% if (!permisosMios.isEmpty()) { %>
                        <p class="text-xs mb-0"><b><%=fmt2(totalHorasPermisos)%></b> h en total &middot; <b><%=fmt2(totalDiasPermisos)%></b> dias descontados de vacaciones</p>
                        <% } %>
                    </div>
                    <div class="card-body px-0 pt-0 pb-2">
                        <div class="table-responsive p-3">
                            <table class="table align-items-center mb-0">
                                <thead>
                                    <tr>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Dia</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Motivo</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Horas</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Detalle</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Descuenta de vacaciones</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (permisosMios.isEmpty()) { %>
                                    <tr><td colspan="5" class="text-center text-muted py-4">No tienes permisos registrados.</td></tr>
                                    <% } %>
                                    <% for (String[] pm : permisosMios) { %>
                                    <tr>
                                        <td><p class="text-xs mb-0"><%=pm[0]%> <span class="text-secondary">&middot; <%=pm[1]%></span></p></td>
                                        <td><span class="badge badge-sm bg-gradient-<%= "PERSONAL".equals(pm[3]) ? "warning" : ("SALUD".equals(pm[3]) ? "danger" : ("ESTUDIO".equals(pm[3]) ? "info" : "secondary")) %>"><%=pm[3]%></span></td>
                                        <td class="text-center"><p class="text-xs font-weight-bold mb-0"><%=fmt2(Double.parseDouble(pm[2]))%></p></td>
                                        <td><p class="text-xs mb-0"><%= pm[4] != null ? pm[4].replace("&","&amp;").replace("<","&lt;").replace(">","&gt;") : "-" %></p></td>
                                        <td class="text-center">
                                            <% if ("S".equals(pm[5])) { %><span class="badge badge-sm bg-gradient-warning">-<%=fmt2(Double.parseDouble(pm[6]))%> dias</span>
                                            <% } else { %><span class="text-xs text-secondary">No</span><% } %>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-12">
                <div class="card mb-4">
                    <div class="card-header pb-0">
                        <h6>Mis solicitudes</h6>
                    </div>
                    <div class="card-body px-0 pt-0 pb-2">
                        <div class="table-responsive p-3">
                            <table class="table align-items-center mb-0">
                                <thead>
                                    <tr>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Fecha Solicitud</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Periodo</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Desde</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Hasta</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Dias</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Estado</th>
                                        <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Motivo del rechazo</th>
                                        <th class="text-center text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Acciones</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        try (Connection cnSol = Servlets.Conexion.getConnection()) {
                                            if (cnSol != null) {
                                                try (PreparedStatement stSol = cnSol.prepareStatement(
                                                        "SELECT TO_CHAR(FECHA_SOLICITUD,'DD/MM/YYYY'), NUM_PERIODO, " +
                                                        "TO_CHAR(FECHA_DESDE,'DD/MM/YYYY'), TO_CHAR(FECHA_HASTA,'DD/MM/YYYY'), " +
                                                        "DIAS_SOLICITADOS, ESTADO, ID_SOLICITUD, COMENTARIO_JEFE, COMENTARIO_ADMIN, " +
                                                        "TO_CHAR(FECHA_DESDE,'YYYY-MM-DD'), TO_CHAR(FECHA_HASTA,'YYYY-MM-DD') " +
                                                        "FROM VAC_SOLICITUD WHERE ID_USUARIO = ? ORDER BY FECHA_SOLICITUD DESC")) {
                                                    stSol.setInt(1, idUsuarioSesion);
                                                    try (ResultSet rsSol = stSol.executeQuery()) {
                                                        boolean haySol = false;
                                                        while (rsSol.next()) {
                                                            haySol = true;
                                                            String estadoSol = rsSol.getString(6);
                                                            boolean cancelada = "CANCELADO".equals(estadoSol);
                                                            boolean jefeAprobado = !"PENDIENTE_JEFE".equals(estadoSol) && !"RECHAZADO_JEFE".equals(estadoSol);
                                                            boolean jefeRechazado = "RECHAZADO_JEFE".equals(estadoSol);
                                                            boolean adminAlcanzado = jefeAprobado;
                                                            boolean adminAprobado = "APROBADO".equals(estadoSol) || "RECIBIDO".equals(estadoSol);
                                                            boolean adminRechazado = "RECHAZADO_ADMIN".equals(estadoSol);
                                                            String motivoRechazo = jefeRechazado ? rsSol.getString(8) : (adminRechazado ? rsSol.getString(9) : null);
                                                    %>
                                                    <tr<%= cancelada ? " style=\"opacity:.6\"" : "" %>>
                                                        <td><p class="text-xs mb-0"><%=rsSol.getString(1)%></p></td>
                                                        <td><p class="text-xs mb-0"><%=rsSol.getString(2)%></p></td>
                                                        <td><p class="text-xs mb-0"><%=rsSol.getString(3)%></p></td>
                                                        <td><p class="text-xs mb-0"><%=rsSol.getString(4)%></p></td>
                                                        <td class="text-center"><p class="text-xs font-weight-bold mb-0"><%=fmt2(rsSol.getDouble(5))%></p></td>
                                                        <td>
                                                            <% if (cancelada) { %>
                                                            <span class="badge badge-sm bg-gradient-secondary"><i class="fa fa-ban me-1"></i>Cancelada</span>
                                                            <% } else { %>
                                                            <div class="d-flex align-items-center gap-1 flex-wrap">
                                                                <span class="badge badge-sm bg-gradient-success" title="Solicitante"><i class="fa fa-check"></i> Solicitante</span>
                                                                <i class="fa fa-arrow-right text-xs text-secondary"></i>
                                                                <% if (jefeRechazado) { %>
                                                                <span class="badge badge-sm bg-gradient-danger" title="Jefe directo"><i class="fa fa-times"></i> Jefe</span>
                                                                <% } else if (jefeAprobado) { %>
                                                                <span class="badge badge-sm bg-gradient-success" title="Jefe directo"><i class="fa fa-check"></i> Jefe</span>
                                                                <% } else { %>
                                                                <span class="badge badge-sm bg-gradient-warning" title="Jefe directo"><i class="fa fa-clock"></i> Jefe</span>
                                                                <% } %>
                                                                <i class="fa fa-arrow-right text-xs text-secondary"></i>
                                                                <% if (adminRechazado) { %>
                                                                <span class="badge badge-sm bg-gradient-danger" title="Administracion"><i class="fa fa-times"></i> Admin.</span>
                                                                <% } else if (adminAprobado) { %>
                                                                <span class="badge badge-sm bg-gradient-success" title="Administracion"><i class="fa fa-check"></i> Admin.</span>
                                                                <% } else if (adminAlcanzado) { %>
                                                                <span class="badge badge-sm bg-gradient-warning" title="Administracion"><i class="fa fa-clock"></i> Admin.</span>
                                                                <% } else { %>
                                                                <span class="badge badge-sm bg-gradient-secondary" title="Administracion"><i class="fa fa-circle"></i> Admin.</span>
                                                                <% } %>
                                                            </div>
                                                            <% } %>
                                                        </td>
                                                        <td><p class="text-xs mb-0"><%=motivoRechazo != null ? motivoRechazo : "-"%></p></td>
                                                        <td class="text-center">
                                                            <div class="d-flex justify-content-center gap-1">
                                                            <% if ("PENDIENTE_JEFE".equals(estadoSol)) { %>
                                                            <button type="button" class="btn btn-xs btn-outline-warning py-1 btn-editar-solicitud" title="Editar las fechas (mientras tu jefe no la haya aprobado)"
                                                                    data-id="<%=rsSol.getString(7)%>" data-desde="<%=rsSol.getString(10)%>" data-hasta="<%=rsSol.getString(11)%>">
                                                                <i class="fa fa-pencil"></i>
                                                            </button>
                                                            <% } %>
                                                            <% if ("PENDIENTE_JEFE".equals(estadoSol)) { %>
                                                            <form action="../VAC_CancelarSolicitud" method="POST" class="d-inline m-0"
                                                                  onsubmit="return confirm('¿Seguro que deseas cancelar esta solicitud de vacaciones? Tus días volverán a tu saldo.');">
                                                                <input type="hidden" name="idSolicitud" value="<%=rsSol.getString(7)%>">
                                                                <button type="submit" class="btn btn-xs btn-outline-danger py-1" title="Cancelar esta solicitud (mientras tu jefe no la haya aprobado)">
                                                                    <i class="fa fa-ban"></i>
                                                                </button>
                                                            </form>
                                                            <% } %>
                                                            <% if (!cancelada) { %>
                                                            <a class="btn btn-xs btn-outline-info py-1" href="../VAC_ImprimirSolicitud?id=<%=rsSol.getString(7)%>" target="_blank">
                                                                <i class="fa fa-print"></i>
                                                            </a>
                                                            <% } %>
                                                            </div>
                                                        </td>
                                                    </tr>
                                                    <%
                                                        }
                                                        if (!haySol) {
                                                    %>
                                                    <tr><td colspan="8" class="text-center text-muted py-4">No tienes solicitudes registradas.</td></tr>
                                                    <%
                                                        }
                                                    }
                                                } catch (Exception ex) { ex.printStackTrace(); }
                                            }
                                        } catch (Exception ex) { ex.printStackTrace(); }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <% } %>
    </div>
</main>

<%-- Modal: nueva solicitud de vacaciones --%>
<div class="modal fade" id="modalSolicitar" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <form action="../VAC_InsertarSolicitud" method="post" id="formSolicitar">
                <div class="modal-header" style="background:#f0ad4e;">
                    <h5 class="modal-title text-white"><i class="fa fa-umbrella-beach me-2"></i>Nueva Solicitud de Vacaciones</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter:invert(1) brightness(2);"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-6 form-group mb-3">
                            <label>Fecha desde</label>
                            <input type="date" name="fechaDesde" id="solFechaDesde" class="form-control" required>
                        </div>
                        <div class="col-6 form-group mb-3">
                            <label>Fecha hasta</label>
                            <input type="date" name="fechaHasta" id="solFechaHasta" class="form-control" required>
                        </div>
                    </div>
                    <% if (retroLimite != null) { %>
                    <div class="alert alert-info py-2 px-3 mb-2 text-sm">
                        <i class="fa fa-history me-1"></i>
                        Esta habilitado el registro de <b>vacaciones ya gozadas</b> hasta el <b><%=retroLimite%></b>.
                        Para ellas, ambas fechas deben ser anteriores a hoy. Si todavia no tienes dias ganados (menos de 1 a&ntilde;o) o no te alcanzan, marca <b>solicitud anticipada</b> y explica el motivo. Pasada esa fecha solo se aceptan fechas desde hoy.
                    </div>
                    <% } %>
                    <div id="solResumen" class="alert alert-secondary py-2 px-3 mb-2" style="display:none;"></div>
                    <div class="form-check mt-3">
                        <input class="form-check-input" type="checkbox" name="anticipada" id="solAnticipada" value="on">
                        <label class="form-check-label text-sm" for="solAnticipada">
                            Es una solicitud anticipada (adelanto acordado con Administracion, o dias ya gozados antes de ganarlos)
                        </label>
                    </div>
                    <div id="solJustificacionWrap" class="form-group mt-2 mb-0" style="display:none;">
                        <label>Justificacion del adelanto</label>
                        <textarea name="justificacionAnticipo" id="solJustificacion" class="form-control" rows="2"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-warning btn-sm" id="btnEnviarSolicitud"><i class="fa fa-paper-plane me-1"></i>Enviar Solicitud</button>
                </div>
            </form>
        </div>
    </div>
</div>

<%-- Modal: editar fechas de una solicitud pendiente del jefe --%>
<div class="modal fade" id="modalEditarSolicitud" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <form action="../VAC_EditarSolicitud" method="post" id="formEditarSolicitud">
                <input type="hidden" name="idSolicitud" id="edSolId">
                <div class="modal-header" style="background:#f0ad4e;">
                    <h5 class="modal-title text-white"><i class="fa fa-pencil me-2"></i>Editar solicitud de vacaciones</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter:invert(1) brightness(2);"></button>
                </div>
                <div class="modal-body">
                    <p class="text-sm text-muted mb-3">Puedes cambiar las fechas mientras tu jefe directo no la haya aprobado ni rechazado. Se vuelven a validar tus d&iacute;as disponibles.</p>
                    <div class="row">
                        <div class="col-6 form-group mb-3"><label>Fecha desde</label><input type="date" name="fechaDesde" id="edFechaDesde" class="form-control" required></div>
                        <div class="col-6 form-group mb-3"><label>Fecha hasta</label><input type="date" name="fechaHasta" id="edFechaHasta" class="form-control" required></div>
                    </div>
                    <div id="edResumen" class="alert alert-secondary py-2 px-3 mb-0" style="display:none;"></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-warning btn-sm" id="edBtnGuardar"><i class="fa fa-save me-1"></i>Guardar cambios</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="../assets/js/core/popper.min.js"></script>
<script src="../assets/js/core/bootstrap.min.js"></script>
<script src="../assets/js/plugins/perfect-scrollbar.min.js"></script>
<script src="../assets/js/plugins/smooth-scrollbar.min.js"></script>
<script src="../assets/js/argon-dashboard.min.js?v=2.0.4"></script>
<script src="../assets/js/custom-sidenav-toggle.js"></script>
<script>
    (function () {
        var inputDesde = document.getElementById('solFechaDesde');
        var inputHasta = document.getElementById('solFechaHasta');
        var resumen = document.getElementById('solResumen');
        var btnEnviar = document.getElementById('btnEnviarSolicitud');
        var chkAnticipada = document.getElementById('solAnticipada');
        var justificacionWrap = document.getElementById('solJustificacionWrap');
        var justificacionInput = document.getElementById('solJustificacion');
        if (!inputDesde) return;

        chkAnticipada.addEventListener('change', function () {
            justificacionWrap.style.display = chkAnticipada.checked ? '' : 'none';
            justificacionInput.required = chkAnticipada.checked;
            if (!chkAnticipada.checked) justificacionInput.value = '';
        });

        function parseFecha(v) {
            if (!v) return null;
            var partes = v.split('-');
            return new Date(Number(partes[0]), Number(partes[1]) - 1, Number(partes[2]));
        }

        // Factor de proporcionalidad Art. 69 CT: 15 calendario / 11 habiles.
        var FACTOR_VAC = 15 / 11;
        function contarDiasHabiles(desde, hasta){
            var n = 0;
            var d = new Date(desde);
            while (d <= hasta) {
                var dow = d.getDay();     // 0=domingo, 6=sabado
                if (dow !== 0 && dow !== 6) n++;
                d.setDate(d.getDate() + 1);
            }
            return n;
        }

        function revisar() {
            var desde = parseFecha(inputDesde.value);
            var hasta = parseFecha(inputHasta.value);
            resumen.style.display = 'none';
            btnEnviar.disabled = false;

            if (!desde || !hasta || hasta < desde) return;

            var diasCal = Math.round((hasta - desde) / (1000 * 60 * 60 * 24)) + 1;
            var diasHab = contarDiasHabiles(desde, hasta);
            var equivalente = (Math.round(diasHab * FACTOR_VAC * 100) / 100).toFixed(2);

            resumen.style.display = '';
            if (diasHab === 0) {
                resumen.innerHTML =
                    '<i class="fa fa-exclamation-triangle me-1"></i> ' +
                    'El rango no contiene d&iacute;as h&aacute;biles (L-V). ' +
                    'Elige al menos un d&iacute;a laborable.';
                btnEnviar.disabled = true;
                return;
            }
            resumen.innerHTML =
                'Periodo: <b>' + diasCal + '</b> dia(s) calendario &middot; ' +
                '<b>' + diasHab + '</b> h&aacute;bil(es) (L-V)<br>' +
                '<i class="fa fa-info-circle me-1"></i> Se te descontar&aacute;n <b>' + equivalente + '</b> d&iacute;as del saldo ' +
                '(' + diasHab + ' &times; 1.3636, factor Art. 69 CT: 15 calendario = 11 h&aacute;biles)';
        }

        inputDesde.addEventListener('change', revisar);
        inputHasta.addEventListener('change', revisar);
    })();
</script>
<script>
    (function () {
        var d = document.getElementById('edFechaDesde'), h = document.getElementById('edFechaHasta'), res = document.getElementById('edResumen'), btn = document.getElementById('edBtnGuardar');
        if (!d) return;
        var FACTOR = 15 / 11;
        function pf(v) { if (!v) return null; var p = v.split('-'); return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2])); }
        function habiles(a, b) { var n = 0, x = new Date(a); while (x <= b) { var w = x.getDay(); if (w !== 0 && w !== 6) n++; x.setDate(x.getDate() + 1); } return n; }
        function revisar() {
            var a = pf(d.value), b = pf(h.value); res.style.display = 'none'; btn.disabled = false;
            if (!a || !b || b < a) return;
            var dc = Math.round((b - a) / 86400000) + 1, dh = habiles(a, b);
            res.style.display = '';
            if (dh === 0) { res.innerHTML = '<i class="fa fa-exclamation-triangle me-1"></i> El rango no contiene d&iacute;as h&aacute;biles (L-V).'; btn.disabled = true; return; }
            res.innerHTML = 'Periodo: <b>' + dc + '</b> d&iacute;a(s) calendario &middot; <b>' + dh + '</b> h&aacute;bil(es)<br><i class="fa fa-info-circle me-1"></i> Se descontar&aacute;n <b>' + (Math.round(dh * FACTOR * 100) / 100).toFixed(2) + '</b> d&iacute;as del saldo (' + dh + ' &times; 1.3636)';
        }
        d.addEventListener('change', revisar); h.addEventListener('change', revisar);
        Array.prototype.forEach.call(document.querySelectorAll('.btn-editar-solicitud'), function (b) {
            b.addEventListener('click', function () {
                document.getElementById('edSolId').value = b.getAttribute('data-id');
                d.value = b.getAttribute('data-desde'); h.value = b.getAttribute('data-hasta');
                revisar();
                new bootstrap.Modal(document.getElementById('modalEditarSolicitud')).show();
            });
        });
    })();
</script>
</body>
</html>
