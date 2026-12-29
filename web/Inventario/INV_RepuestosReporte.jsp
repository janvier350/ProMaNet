<%--
    Document   : INV_RepuestosReporte
    Reporte de gastos en repuestos y reparaciones de equipos (scripts 061 y 062): por equipo, departamento, empresa, tipo o mes,
    con detalle exportable a Excel/PDF, equipos con mayor gasto frente a su valor de compra y garantias por vencer.
    El departamento y la empresa de cada gasto se fijan al registrar el repuesto (no cambian si el equipo o el usuario se mueven despues).
    Permisos: INVENTARIO_REPUESTOS_VER / INVENTARIO_REPUESTOS_GESTIONAR.
--%>
<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.util.*"%>
<%!
    private static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private static String money(double d) { return "$" + String.format(Locale.US, "%,.2f", d); }
    private static final String TOTAL = "NVL(r.CANTIDAD * r.COSTO_UNITARIO, 0)";
%>
<%
    String nombre = (String) session.getAttribute("nombre"), apellidos = (String) session.getAttribute("apellidos");
    if (session.getAttribute("usuario") == null || session.isNew()) { response.sendRedirect("../sesionExpirada.jsp"); return; }
    if (!INVENTARIO.INV_RepuestoHelper.puedeVer(session)) { response.sendRedirect("../sesionInvalida.jsp"); return; }
    request.setAttribute("sidenav_active", "inv_rep");
    request.setCharacterEncoding("UTF-8");

    java.time.LocalDate hoy = java.time.LocalDate.now();
    String desde = request.getParameter("desde"), hasta = request.getParameter("hasta");
    java.time.LocalDate dDesde, dHasta;
    try { dDesde = java.time.LocalDate.parse(desde); } catch (Exception e) { dDesde = java.time.LocalDate.of(hoy.getYear(), 1, 1); }
    try { dHasta = java.time.LocalDate.parse(hasta); } catch (Exception e) { dHasta = hoy; }
    String fDepto = request.getParameter("depto"), fEmpresa = request.getParameter("empresa"), fTipo = request.getParameter("tipo"), fQ = request.getParameter("q");
    String vista = request.getParameter("vista");
    Map<String, String> agrupar = new LinkedHashMap<>();
    agrupar.put("equipo", "e.MARCA || ' ' || e.MODELO || ' (S/N ' || NVL(e.SERIAL, '-') || ')'");
    agrupar.put("departamento", "NVL(r.DEPARTAMENTO, 'SIN DEPARTAMENTO')");
    agrupar.put("empresa", "NVL(r.EMPRESA, 'SIN EMPRESA')");
    agrupar.put("tipo", "r.TIPO");
    agrupar.put("mes", "TO_CHAR(r.FECHA, 'YYYY-MM')");
    agrupar.put("usuario", "NVL(ua.NOMBRE || ' ' || ua.APELLIDOS, 'SIN USUARIO')");
    if (vista == null || !agrupar.containsKey(vista)) vista = "departamento";
    Map<String, String> vistaTxt = new LinkedHashMap<>();
    vistaTxt.put("equipo", "Equipo"); vistaTxt.put("departamento", "Departamento"); vistaTxt.put("empresa", "Empresa");
    vistaTxt.put("tipo", "Tipo de repuesto"); vistaTxt.put("mes", "Mes"); vistaTxt.put("usuario", "Usuario que tenía el equipo");

    StringBuilder where = new StringBuilder("r.ESTADO = 'A' AND r.FECHA >= ? AND r.FECHA <= ? ");
    List<Object> params = new ArrayList<>(); params.add(java.sql.Date.valueOf(dDesde)); params.add(java.sql.Date.valueOf(dHasta));
    if (fDepto != null && !fDepto.isEmpty()) { where.append("AND NVL(r.DEPARTAMENTO, 'SIN DEPARTAMENTO') = ? "); params.add(fDepto); }
    if (fEmpresa != null && !fEmpresa.isEmpty()) { where.append("AND NVL(r.EMPRESA, 'SIN EMPRESA') = ? "); params.add(fEmpresa); }
    if (fTipo != null && INVENTARIO.INV_RepuestoHelper.TIPOS.contains(fTipo)) { where.append("AND r.TIPO = ? "); params.add(fTipo); }
    if (fQ != null && !fQ.trim().isEmpty()) { where.append("AND UPPER(e.MARCA || ' ' || e.MODELO || ' ' || NVL(e.SERIAL,'') || ' ' || r.DESCRIPCION) LIKE ? "); params.add("%" + fQ.trim().toUpperCase() + "%"); }
    String from = "FROM INV_REPUESTO r JOIN INV_EQUIPOS e ON e.IDINVEQUIPO = r.IDINVEQUIPO LEFT JOIN USUARIO ua ON ua.IDUSUARIO = r.ID_USUARIO_ASIGNADO WHERE " + where;

    double totalGeneral = 0; int nRegistros = 0, nEquipos = 0, nSinCosto = 0;
    List<Object[]> resumen = new ArrayList<>();   // {grupo, registros, total}
    List<Object[]> detalle = new ArrayList<>();
    List<Object[]> topEquipos = new ArrayList<>(); // {idEquipo, nombre, serial, valor, total, registros}
    List<Object[]> garantias = new ArrayList<>();  // {equipo, descripcion, hasta, dias, idEquipo}
    List<String> deptosOpc = new ArrayList<>(), empresasOpc = new ArrayList<>();
    String errorCarga = null;
    try (Connection cn = Servlets.Conexion.getConnection()) {
        if (cn == null) throw new Exception("sin conexion");
        try (PreparedStatement st = cn.prepareStatement("SELECT DISTINCT NVL(DEPARTAMENTO, 'SIN DEPARTAMENTO') FROM INV_REPUESTO WHERE ESTADO = 'A' ORDER BY 1"); ResultSet rs = st.executeQuery()) { while (rs.next()) deptosOpc.add(rs.getString(1)); }
        try (PreparedStatement st = cn.prepareStatement("SELECT DISTINCT NVL(EMPRESA, 'SIN EMPRESA') FROM INV_REPUESTO WHERE ESTADO = 'A' ORDER BY 1"); ResultSet rs = st.executeQuery()) { while (rs.next()) empresasOpc.add(rs.getString(1)); }
        try (PreparedStatement st = cn.prepareStatement("SELECT COUNT(*), NVL(SUM(" + TOTAL + "), 0), COUNT(DISTINCT r.IDINVEQUIPO), NVL(SUM(CASE WHEN r.COSTO_UNITARIO IS NULL THEN 1 ELSE 0 END), 0) " + from)) {
            for (int i = 0; i < params.size(); i++) st.setObject(i + 1, params.get(i));
            try (ResultSet rs = st.executeQuery()) { rs.next(); nRegistros = rs.getInt(1); totalGeneral = rs.getDouble(2); nEquipos = rs.getInt(3); nSinCosto = rs.getInt(4); }
        }
        try (PreparedStatement st = cn.prepareStatement("SELECT " + agrupar.get(vista) + " AS G, COUNT(*), NVL(SUM(" + TOTAL + "), 0) " + from + " GROUP BY " + agrupar.get(vista) + " ORDER BY 3 DESC, 1")) {
            for (int i = 0; i < params.size(); i++) st.setObject(i + 1, params.get(i));
            try (ResultSet rs = st.executeQuery()) { while (rs.next()) resumen.add(new Object[]{rs.getString(1), rs.getInt(2), rs.getDouble(3)}); }
        }
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT TO_CHAR(r.FECHA,'YYYY-MM-DD'), e.MARCA || ' ' || e.MODELO, NVL(e.SERIAL,'-'), NVL(ua.NOMBRE || ' ' || ua.APELLIDOS, '-'), NVL(r.DEPARTAMENTO,'-'), NVL(r.EMPRESA,'-'), r.TIPO, r.DESCRIPCION, r.CANTIDAD, r.COSTO_UNITARIO, " +
                TOTAL + ", NVL(r.PROVEEDOR,'-'), NVL(r.NRO_FACTURA,'-'), r.IDSOPORTE, r.IDINVEQUIPO " + from + " ORDER BY r.FECHA DESC, r.ID_REPUESTO DESC")) {
            for (int i = 0; i < params.size(); i++) st.setObject(i + 1, params.get(i));
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) detalle.add(new Object[]{rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6), rs.getString(7), rs.getString(8), rs.getInt(9),
                    rs.getObject(10) == null ? null : rs.getDouble(10), rs.getDouble(11), rs.getString(12), rs.getString(13), rs.getObject(14) == null ? null : rs.getInt(14), rs.getInt(15)});
            }
        }
        // Equipos con mayor gasto HISTORICO frente a su valor de compra (no depende del filtro de fechas)
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT * FROM (SELECT e.IDINVEQUIPO, e.MARCA || ' ' || e.MODELO, NVL(e.SERIAL,'-'), e.VALOR_COMPRA, NVL(SUM(" + TOTAL + "), 0) AS T, COUNT(*) " +
                "FROM INV_REPUESTO r JOIN INV_EQUIPOS e ON e.IDINVEQUIPO = r.IDINVEQUIPO WHERE r.ESTADO = 'A' GROUP BY e.IDINVEQUIPO, e.MARCA, e.MODELO, e.SERIAL, e.VALOR_COMPRA ORDER BY T DESC) WHERE ROWNUM <= 15");
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) topEquipos.add(new Object[]{rs.getInt(1), rs.getString(2), rs.getString(3), rs.getObject(4) == null ? null : rs.getDouble(4), rs.getDouble(5), rs.getInt(6)});
        }
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT e.MARCA || ' ' || e.MODELO, r.DESCRIPCION, TO_CHAR(r.GARANTIA_HASTA,'DD/MM/YYYY'), TRUNC(r.GARANTIA_HASTA) - TRUNC(SYSDATE), e.IDINVEQUIPO " +
                "FROM INV_REPUESTO r JOIN INV_EQUIPOS e ON e.IDINVEQUIPO = r.IDINVEQUIPO WHERE r.ESTADO = 'A' AND r.GARANTIA_HASTA >= TRUNC(SYSDATE) AND r.GARANTIA_HASTA <= TRUNC(SYSDATE) + 60 ORDER BY r.GARANTIA_HASTA");
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) garantias.add(new Object[]{rs.getString(1), rs.getString(2), rs.getString(3), rs.getInt(4), rs.getInt(5)});
        }
    } catch (Exception e) {
        e.printStackTrace();
        String em = String.valueOf(e.getMessage());
        errorCarga = (em.contains("ORA-00942") || em.contains("ORA-00904")) ? "Faltan scripts por ejecutar en la base de datos: 061 y 062 (repuestos de equipos)." : "No se pudo cargar el reporte: " + em;
    }
    String filtroResumen = vistaTxt.get(vista);
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>ProMaNet - Gastos en repuestos</title>
<link href="https://fonts.googleapis.com/css?family=Open+Sans:300,400,600,700" rel="stylesheet" />
<link href="../assets/css/nucleo-icons.css" rel="stylesheet" />
<link href="../assets/css/nucleo-svg.css" rel="stylesheet" />
<script src="https://kit.fontawesome.com/42d5adcbca.js" crossorigin="anonymous"></script>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link id="pagestyle" href="../assets/css/argon-dashboard.css?v=2.0.4" rel="stylesheet" />
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
<script src="https://cdn.datatables.net/1.13.7/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.4.2/js/dataTables.buttons.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jszip/3.10.1/jszip.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.2.7/pdfmake.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.2.7/vfs_fonts.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.4.2/js/buttons.html5.min.js"></script>
</head>
<body class="g-sidenav-show bg-gray-100">
<%@ include file="/_sidenav.jspf" %>
<div class="min-height-300 bg-primary position-absolute w-100"></div>
<main class="main-content position-relative border-radius-lg">
    <nav class="navbar navbar-main navbar-expand-lg px-0 mx-4 shadow-none border-radius-xl">
        <div class="container-fluid py-1 px-3">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb bg-transparent mb-0 pb-0 pt-1 px-0">
                    <li class="breadcrumb-item text-sm"><a class="opacity-5 text-white" href="../Proyectos/PRO_Dashboard.jsp">Menu</a></li>
                    <li class="breadcrumb-item text-sm text-white active">Gastos en repuestos</li>
                </ol>
                <h6 class="font-weight-bolder text-white mb-0">Gastos en repuestos y reparaciones</h6>
            </nav>
            <div class="ms-auto"><span class="nav-link text-white font-weight-bold px-0"><i class="fa fa-user me-1"></i> <%=esc(nombre)%> <%=esc(apellidos)%></span></div>
        </div>
    </nav>
    <div class="container-fluid py-4">
        <% if (errorCarga != null) { %><div class="alert alert-warning text-white"><i class="fas fa-triangle-exclamation me-1"></i><%=esc(errorCarga)%></div><% } %>

        <!-- Filtros -->
        <div class="card mb-4"><div class="card-body p-3">
            <form method="get" class="row g-2 align-items-end">
                <div class="col-6 col-md-2"><label class="text-xxs text-uppercase font-weight-bold">Desde</label><input type="date" name="desde" class="form-control form-control-sm" value="<%=dDesde%>"></div>
                <div class="col-6 col-md-2"><label class="text-xxs text-uppercase font-weight-bold">Hasta</label><input type="date" name="hasta" class="form-control form-control-sm" value="<%=dHasta%>"></div>
                <div class="col-6 col-md-2"><label class="text-xxs text-uppercase font-weight-bold">Departamento</label>
                    <select name="depto" class="form-control form-control-sm"><option value="">Todos</option>
                    <% for (String d : deptosOpc) { %><option value="<%=esc(d)%>"<%= d.equals(fDepto) ? " selected" : "" %>><%=esc(d)%></option><% } %></select></div>
                <div class="col-6 col-md-2"><label class="text-xxs text-uppercase font-weight-bold">Empresa</label>
                    <select name="empresa" class="form-control form-control-sm"><option value="">Todas</option>
                    <% for (String d : empresasOpc) { %><option value="<%=esc(d)%>"<%= d.equals(fEmpresa) ? " selected" : "" %>><%=esc(d)%></option><% } %></select></div>
                <div class="col-6 col-md-2"><label class="text-xxs text-uppercase font-weight-bold">Tipo</label>
                    <select name="tipo" class="form-control form-control-sm"><option value="">Todos</option>
                    <% for (String t : INVENTARIO.INV_RepuestoHelper.TIPOS) { %><option value="<%=t%>"<%= t.equals(fTipo) ? " selected" : "" %>><%=esc(INVENTARIO.INV_RepuestoHelper.etiquetaTipo(t))%></option><% } %></select></div>
                <div class="col-6 col-md-2"><label class="text-xxs text-uppercase font-weight-bold">Buscar</label><input type="text" name="q" class="form-control form-control-sm" placeholder="equipo, serie, repuesto" value="<%=esc(fQ)%>"></div>
                <div class="col-8 col-md-3"><label class="text-xxs text-uppercase font-weight-bold">Agrupar el resumen por</label>
                    <select name="vista" class="form-control form-control-sm">
                    <% for (Map.Entry<String, String> v : vistaTxt.entrySet()) { %><option value="<%=v.getKey()%>"<%= v.getKey().equals(vista) ? " selected" : "" %>><%=esc(v.getValue())%></option><% } %></select></div>
                <div class="col-4 col-md-3"><button type="submit" class="btn bg-gradient-primary btn-sm mb-0 w-100"><i class="fas fa-filter me-1"></i>Aplicar</button></div>
            </form>
        </div></div>

        <!-- KPIs -->
        <div class="row">
            <div class="col-lg-3 col-sm-6 mb-4"><div class="card"><div class="card-body p-3"><p class="text-sm mb-0 text-uppercase font-weight-bold">Total gastado</p><h4 class="font-weight-bolder mb-0"><%=money(totalGeneral)%></h4><p class="mb-0 text-xs text-secondary"><%=dDesde%> a <%=dHasta%></p></div></div></div>
            <div class="col-lg-3 col-sm-6 mb-4"><div class="card"><div class="card-body p-3"><p class="text-sm mb-0 text-uppercase font-weight-bold">Registros</p><h4 class="font-weight-bolder mb-0"><%=nRegistros%></h4><p class="mb-0 text-xs text-secondary">repuestos y reparaciones</p></div></div></div>
            <div class="col-lg-3 col-sm-6 mb-4"><div class="card"><div class="card-body p-3"><p class="text-sm mb-0 text-uppercase font-weight-bold">Equipos intervenidos</p><h4 class="font-weight-bolder mb-0"><%=nEquipos%></h4><p class="mb-0 text-xs text-secondary">promedio <%= nEquipos == 0 ? "$0.00" : money(totalGeneral / nEquipos) %> por equipo</p></div></div></div>
            <div class="col-lg-3 col-sm-6 mb-4"><div class="card"><div class="card-body p-3"><p class="text-sm mb-0 text-uppercase font-weight-bold">Sin costo</p><h4 class="font-weight-bolder mb-0 <%= nSinCosto > 0 ? "text-warning" : "" %>"><%=nSinCosto%></h4><p class="mb-0 text-xs text-secondary">no suman al total hasta completarlos</p></div></div></div>
        </div>

        <div class="row">
            <!-- Resumen agrupado -->
            <div class="col-lg-6 mb-4"><div class="card h-100">
                <div class="card-header pb-0"><h6>Resumen por <%=esc(filtroResumen.toLowerCase())%></h6></div>
                <div class="card-body p-3">
                    <% if (resumen.isEmpty()) { %><p class="text-secondary text-sm mb-0">Sin gastos en el periodo y filtros elegidos.</p><% } else { %>
                    <div class="table-responsive"><table class="table table-sm align-middle mb-0">
                        <thead><tr><th class="text-xxs text-uppercase text-secondary"><%=esc(filtroResumen)%></th><th class="text-xxs text-uppercase text-secondary text-center">Registros</th><th class="text-xxs text-uppercase text-secondary text-end">Total</th><th class="text-xxs text-uppercase text-secondary" style="width:28%">%</th></tr></thead>
                        <tbody>
                        <% for (Object[] r : resumen) { double t = (Double) r[2]; double pct = totalGeneral > 0 ? t * 100.0 / totalGeneral : 0;
                            String g = String.valueOf(r[0]); if ("tipo".equals(vista)) g = INVENTARIO.INV_RepuestoHelper.etiquetaTipo(g); %>
                            <tr><td class="text-xs"><%=esc(g)%></td><td class="text-xs text-center"><%=r[1]%></td><td class="text-xs text-end font-weight-bold"><%=money(t)%></td>
                                <td><div class="progress" style="height:8px"><div class="progress-bar bg-gradient-info" style="width:<%=String.format(Locale.US, "%.1f", pct)%>%"></div></div><span class="text-xxs text-secondary"><%=String.format(Locale.US, "%.1f", pct)%>%</span></td></tr>
                        <% } %>
                        </tbody>
                    </table></div>
                    <% } %>
                </div>
            </div></div>

            <!-- Garantias -->
            <div class="col-lg-6 mb-4"><div class="card h-100">
                <div class="card-header pb-0"><h6><i class="fas fa-shield-halved me-2 text-success"></i>Garantías que vencen en los próximos 60 días</h6></div>
                <div class="card-body p-3">
                    <% if (garantias.isEmpty()) { %><p class="text-secondary text-sm mb-0">No hay garantías por vencer.</p><% } else { %>
                    <div class="table-responsive"><table class="table table-sm align-middle mb-0">
                        <thead><tr><th class="text-xxs text-uppercase text-secondary">Equipo</th><th class="text-xxs text-uppercase text-secondary">Repuesto</th><th class="text-xxs text-uppercase text-secondary">Vence</th><th></th></tr></thead>
                        <tbody>
                        <% for (Object[] g : garantias) { int dias = (Integer) g[3]; %>
                            <tr><td class="text-xs"><%=esc((String) g[0])%></td><td class="text-xs"><%=esc((String) g[1])%></td>
                                <td class="text-xs text-nowrap"><%=g[2]%> <span class="badge badge-sm bg-gradient-<%= dias <= 15 ? "danger" : (dias <= 30 ? "warning" : "info") %>"><%=dias%> d</span></td>
                                <td><button type="button" class="btn btn-xs btn-outline-secondary py-1 mb-0" data-rp-abrir data-equipo="<%=g[4]%>" data-titulo="<%=esc((String) g[0])%>"><i class="fas fa-screwdriver-wrench"></i></button></td></tr>
                        <% } %>
                        </tbody>
                    </table></div>
                    <p class="text-xxs text-secondary mt-2 mb-0">Si un repuesto falla antes de esta fecha, se reclama al proveedor con la factura registrada.</p>
                    <% } %>
                </div>
            </div></div>
        </div>

        <!-- Equipos con mayor gasto -->
        <div class="card mb-4">
            <div class="card-header pb-0"><h6><i class="fas fa-triangle-exclamation me-2 text-warning"></i>Equipos con mayor gasto histórico · ¿reparar o reponer?</h6>
                <p class="text-xs text-secondary mb-0">Compara el gasto total en repuestos con el valor de compra (se registra desde el historial de cada equipo). Desde 50 % conviene evaluar reponerlo.</p></div>
            <div class="card-body p-3">
                <% if (topEquipos.isEmpty()) { %><p class="text-secondary text-sm mb-0">Aún no hay repuestos registrados.</p><% } else { %>
                <div class="table-responsive"><table class="table table-sm align-middle mb-0">
                    <thead><tr><th class="text-xxs text-uppercase text-secondary">Equipo</th><th class="text-xxs text-uppercase text-secondary">Serie</th><th class="text-xxs text-uppercase text-secondary text-end">Valor de compra</th><th class="text-xxs text-uppercase text-secondary text-end">Gastado</th><th class="text-xxs text-uppercase text-secondary text-center">% del valor</th><th class="text-xxs text-uppercase text-secondary text-center">Registros</th><th></th></tr></thead>
                    <tbody>
                    <% for (Object[] t : topEquipos) { Double valor = (Double) t[3]; double gastado = (Double) t[4];
                        double pct = (valor != null && valor > 0) ? gastado * 100.0 / valor : -1;
                        String cls = pct < 0 ? "secondary" : (pct >= 50 ? "danger" : (pct >= 30 ? "warning" : "success")); %>
                        <tr><td class="text-xs"><%=esc((String) t[1])%></td><td class="text-xs"><%=esc((String) t[2])%></td>
                            <td class="text-xs text-end"><%= valor == null ? "<span class='text-secondary'>sin registrar</span>" : money(valor) %></td>
                            <td class="text-xs text-end font-weight-bold"><%=money(gastado)%></td>
                            <td class="text-center"><span class="badge badge-sm bg-gradient-<%=cls%>"><%= pct < 0 ? "—" : String.format(Locale.US, "%.0f", pct) + " %" %></span></td>
                            <td class="text-xs text-center"><%=t[5]%></td>
                            <td><button type="button" class="btn btn-xs btn-outline-secondary py-1 mb-0" data-rp-abrir data-equipo="<%=t[0]%>" data-titulo="<%=esc((String) t[1])%>"><i class="fas fa-screwdriver-wrench"></i> Historial</button></td></tr>
                    <% } %>
                    </tbody>
                </table></div>
                <% } %>
            </div>
        </div>

        <!-- Detalle -->
        <div class="card mb-4">
            <div class="card-header pb-0"><h6>Detalle de repuestos y reparaciones</h6></div>
            <div class="card-body p-3">
                <div class="table-responsive">
                    <table class="table table-sm align-middle" id="tablaDetalle" style="width:100%">
                        <thead><tr>
                            <th>Fecha</th><th>Equipo</th><th>Serie</th><th>Usuario</th><th>Departamento</th><th>Empresa</th><th>Tipo</th><th>Descripción</th><th>Cant.</th><th>Unitario</th><th>Total</th><th>Proveedor</th><th>Factura</th><th>Ticket</th>
                        </tr></thead>
                        <tbody>
                        <% for (Object[] d : detalle) { %>
                            <tr><td><%=d[0]%></td><td><%=esc((String) d[1])%></td><td><%=esc((String) d[2])%></td><td><%=esc((String) d[3])%></td><td><%=esc((String) d[4])%></td><td><%=esc((String) d[5])%></td>
                                <td><%=esc(INVENTARIO.INV_RepuestoHelper.etiquetaTipo((String) d[6]))%></td><td><%=esc((String) d[7])%></td><td><%=d[8]%></td>
                                <td><%= d[9] == null ? "falta costo" : String.format(Locale.US, "%.2f", (Double) d[9]) %></td><td><%=String.format(Locale.US, "%.2f", (Double) d[10])%></td>
                                <td><%=esc((String) d[11])%></td><td><%=esc((String) d[12])%></td><td><%= d[13] == null ? "" : "#" + d[13] %></td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</main>
<script src="../assets/js/core/popper.min.js"></script>
<script src="../assets/js/core/bootstrap.min.js"></script>
<script>
$(function () {
    var titulo = 'Gastos en repuestos <%=dDesde%> a <%=dHasta%>';
    $('#tablaDetalle').DataTable({
        pageLength: 25, order: [[0, 'desc']], dom: 'Bfrtip',
        buttons: [
            { extend: 'excelHtml5', text: '<i class="fas fa-file-excel me-1"></i>Excel', className: 'btn btn-sm btn-success mb-2', title: titulo },
            { extend: 'pdfHtml5', text: '<i class="fas fa-file-pdf me-1"></i>PDF', className: 'btn btn-sm btn-danger mb-2', title: titulo, orientation: 'landscape', pageSize: 'A4' }
        ],
        language: { search: 'Buscar:', zeroRecords: 'Sin registros', info: 'Mostrando _START_ a _END_ de _TOTAL_', infoEmpty: 'Sin registros', paginate: { previous: 'Anterior', next: 'Siguiente' } }
    });
});
</script>
<%@ include file="/_repuestos_modal.jspf" %>
</body>
</html>
