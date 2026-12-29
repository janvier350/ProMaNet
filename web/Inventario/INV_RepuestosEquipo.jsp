<%--
    Fragmento (sin layout) con el historial de repuestos y reparaciones de un equipo, su total gastado y las fotos.
    Lo cargan por fetch los modales de web/assets/js/repuestos.js. ?id=IDINVEQUIPO [&tk=ticket a resaltar]
    Permisos: INVENTARIO_REPUESTOS_VER / INVENTARIO_REPUESTOS_GESTIONAR (script 061).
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
%>
<%
    response.setHeader("Cache-Control", "no-store");
    if (session.getAttribute("usuario") == null) { out.print("<p class='text-danger'>Sesión expirada.</p>"); return; }
    if (!INVENTARIO.INV_RepuestoHelper.puedeVer(session)) { out.print("<p class='text-danger'>Sin permiso.</p>"); return; }
    boolean gestionar = INVENTARIO.INV_RepuestoHelper.puedeGestionar(session);
    int idEquipo;
    try { idEquipo = Integer.parseInt(request.getParameter("id").trim()); } catch (Exception e) { out.print("<p class='text-danger'>Equipo inválido.</p>"); return; }
    String tk = request.getParameter("tk");
    String ctx = request.getContextPath();
    java.time.LocalDate hoy = java.time.LocalDate.now();

    List<Object[]> filas = new ArrayList<>();   // {id, fecha, tipo, desc, cant, costo(Double|null), prov, fact, garantia(LocalDate|null), obs, idSoporte, registra}
    Map<Integer, List<Object[]>> fotos = new HashMap<>();   // idRepuesto -> {idFoto, etiqueta}
    double total = 0; int sinCosto = 0;
    Double valorCompra = null;
    String error = null;
    try (Connection cn = Servlets.Conexion.getConnection()) {
        if (cn == null) throw new Exception("sin conexion");
        try (PreparedStatement st = cn.prepareStatement("SELECT VALOR_COMPRA FROM INV_EQUIPOS WHERE IDINVEQUIPO = ?")) {
            st.setInt(1, idEquipo);
            try (ResultSet rs = st.executeQuery()) { if (rs.next() && rs.getObject(1) != null) valorCompra = rs.getDouble(1); }
        }
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT r.ID_REPUESTO, TO_CHAR(r.FECHA,'DD/MM/YYYY'), r.TIPO, r.DESCRIPCION, r.CANTIDAD, r.COSTO_UNITARIO, r.PROVEEDOR, r.NRO_FACTURA, " +
                "r.GARANTIA_HASTA, r.OBSERVACIONES, r.IDSOPORTE, u.NOMBRE || ' ' || u.APELLIDOS, r.DEPARTAMENTO, ua.NOMBRE || ' ' || ua.APELLIDOS " +
                "FROM INV_REPUESTO r LEFT JOIN USUARIO u ON u.IDUSUARIO = r.ID_USUARIO_REGISTRA " +
                "LEFT JOIN USUARIO ua ON ua.IDUSUARIO = r.ID_USUARIO_ASIGNADO " +
                "WHERE r.IDINVEQUIPO = ? AND r.ESTADO = 'A' ORDER BY r.FECHA DESC, r.ID_REPUESTO DESC")) {
            st.setInt(1, idEquipo);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Object c = rs.getObject(6);
                    Double costo = c == null ? null : rs.getDouble(6);
                    java.sql.Date g = rs.getDate(9);
                    filas.add(new Object[]{rs.getInt(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getInt(5), costo, rs.getString(7), rs.getString(8),
                        g == null ? null : g.toLocalDate(), rs.getString(10), rs.getObject(11) == null ? null : rs.getInt(11), rs.getString(12), rs.getString(13), rs.getString(14)});
                    if (costo == null) sinCosto++; else total += costo * rs.getInt(5);
                }
            }
        }
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT f.ID_REPUESTO, f.ID_FOTO, f.ETIQUETA FROM INV_REPUESTO_FOTO f JOIN INV_REPUESTO r ON r.ID_REPUESTO = f.ID_REPUESTO " +
                "WHERE r.IDINVEQUIPO = ? AND r.ESTADO = 'A' ORDER BY f.ID_FOTO")) {
            st.setInt(1, idEquipo);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    fotos.computeIfAbsent(rs.getInt(1), k -> new ArrayList<>()).add(new Object[]{rs.getInt(2), rs.getString(3)});
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
        String em = String.valueOf(e.getMessage());
        error = (em.contains("ORA-00942") || em.contains("ORA-00904")) ? "Faltan scripts por ejecutar en la base de datos: 061 y 062 (repuestos de equipos)." : "No se pudo cargar el historial.";
    }
    if (error != null) { out.print("<p class='text-danger text-sm mb-0'>" + esc(error) + "</p>"); return; }
%>
<div class="d-flex flex-wrap gap-3 align-items-center mb-3">
    <div class="px-3 py-2 border-radius-lg bg-gray-100">
        <div class="text-xxs text-uppercase text-secondary font-weight-bold">Total gastado en repuestos</div>
        <div class="h5 mb-0 font-weight-bolder"><%=money(total)%></div>
    </div>
    <div class="px-3 py-2 border-radius-lg bg-gray-100">
        <div class="text-xxs text-uppercase text-secondary font-weight-bold">Registros</div>
        <div class="h5 mb-0 font-weight-bolder"><%=filas.size()%></div>
    </div>
    <div class="px-3 py-2 border-radius-lg bg-gray-100">
        <div class="text-xxs text-uppercase text-secondary font-weight-bold">Valor de compra del equipo</div>
        <div class="h5 mb-0 font-weight-bolder"><%= valorCompra == null ? "<span class='text-secondary text-sm'>sin registrar</span>" : money(valorCompra) %>
            <% if (gestionar) { %><button type="button" class="btn btn-link btn-sm p-0 ms-1 rp-valor" data-equipo="<%=idEquipo%>" data-actual="<%= valorCompra == null ? "" : String.format(Locale.US, "%.2f", valorCompra) %>" title="Registrar o corregir el valor de compra"><i class="fas fa-pen"></i></button><% } %></div>
    </div>
    <% if (valorCompra != null && valorCompra > 0) {
        double pct = total * 100.0 / valorCompra;
        String cls = pct >= 50 ? "bg-gradient-danger" : (pct >= 30 ? "bg-gradient-warning" : "bg-gradient-success");
        String msg = pct >= 50 ? "Evalúa reponer el equipo" : (pct >= 30 ? "Vigilar: el gasto ya es relevante" : "Gasto dentro de lo normal"); %>
    <div class="px-3 py-2 border-radius-lg bg-gray-100">
        <div class="text-xxs text-uppercase text-secondary font-weight-bold">Gastado vs. valor de compra</div>
        <div class="h5 mb-0 font-weight-bolder"><%=String.format(Locale.US, "%.0f", pct)%>% <span class="badge badge-sm <%=cls%> align-middle"><%=msg%></span></div>
    </div>
    <% } %>
    <% if (sinCosto > 0) { %>
    <span class="badge bg-gradient-warning"><i class="fas fa-exclamation-triangle me-1"></i><%=sinCosto%> sin costo: completarlo para que el total sea real</span>
    <% } %>
</div>
<% if (filas.isEmpty()) { %>
<p class="text-center text-secondary py-4 mb-0">Este equipo aún no tiene repuestos ni reparaciones registrados.</p>
<% } else { %>
<div class="table-responsive">
<table class="table table-sm align-middle mb-0">
    <thead><tr>
        <th class="text-xxs text-uppercase text-secondary">Fecha</th>
        <th class="text-xxs text-uppercase text-secondary">Repuesto / reparación</th>
        <th class="text-xxs text-uppercase text-secondary text-center">Cant.</th>
        <th class="text-xxs text-uppercase text-secondary text-end">Unitario</th>
        <th class="text-xxs text-uppercase text-secondary text-end">Total</th>
        <th class="text-xxs text-uppercase text-secondary">Proveedor / factura</th>
        <th class="text-xxs text-uppercase text-secondary">Garantía</th>
        <th class="text-xxs text-uppercase text-secondary">Fotos</th>
        <% if (gestionar) { %><th></th><% } %>
    </tr></thead>
    <tbody>
    <% for (Object[] f : filas) {
        int idRep = (Integer) f[0]; Double costo = (Double) f[5]; int cant = (Integer) f[4];
        java.time.LocalDate gar = (java.time.LocalDate) f[8]; Integer idSop = (Integer) f[10];
        boolean esteTicket = tk != null && idSop != null && tk.equals(String.valueOf(idSop));
    %>
        <tr<%= esteTicket ? " style='background:#fffbe6'" : "" %>>
            <td class="text-xs text-nowrap"><%=f[1]%></td>
            <td class="text-xs" style="min-width:220px">
                <span class="badge badge-sm bg-gradient-info"><%=esc(INVENTARIO.INV_RepuestoHelper.etiquetaTipo((String) f[2]))%></span>
                <b><%=esc((String) f[3])%></b>
                <% if (f[9] != null) { %><div class="text-secondary" style="white-space:pre-wrap"><i class="fas fa-wrench me-1"></i><%=esc((String) f[9])%></div><% } %>
                <div class="text-xxs text-secondary mt-1">
                    Cargado a <b><%=esc((String) f[12])%></b><%= f[13] != null ? " (" + esc((String) f[13]) + ")" : "" %>
                    &middot; <%= f[11] != null ? "Registró " + esc((String) f[11]) : "" %>
                    <% if (idSop != null) { %> &middot; <a href="<%=ctx%>/Soportes/SOP_AtenderTicket.jsp?idSolicitud=<%=idSop%>">ticket #<%=idSop%></a><%= esteTicket ? " (este ticket)" : "" %><% } %>
                </div>
            </td>
            <td class="text-xs text-center"><%=cant%></td>
            <td class="text-xs text-end text-nowrap">
                <% if (costo == null) { %><span class="badge badge-sm bg-gradient-warning">falta costo</span>
                <% } else { %><%=money(costo)%><% } %>
            </td>
            <td class="text-xs text-end text-nowrap font-weight-bold"><%= costo == null ? "—" : money(costo * cant) %></td>
            <td class="text-xs"><%=esc((String) f[6])%><% if (f[7] != null) { %><div class="text-xxs text-secondary">Fact. <%=esc((String) f[7])%></div><% } %></td>
            <td class="text-xs text-nowrap">
                <% if (gar == null) { %><span class="text-secondary">—</span>
                <% } else if (!gar.isBefore(hoy)) { %><span class="badge badge-sm bg-gradient-success">hasta <%=String.format("%02d/%02d/%d", gar.getDayOfMonth(), gar.getMonthValue(), gar.getYear())%></span>
                <% } else { %><span class="badge badge-sm bg-gradient-secondary">venció <%=String.format("%02d/%02d/%d", gar.getDayOfMonth(), gar.getMonthValue(), gar.getYear())%></span><% } %>
            </td>
            <td>
                <% List<Object[]> fl = fotos.get(idRep); if (fl != null) for (Object[] ft : fl) { boolean fac = "FACTURA".equals(ft[1]); %>
                <a href="#" class="rp-foto d-inline-block me-1 mb-1" data-full="<%=ctx%>/INV_RepuestoFoto?id=<%=ft[0]%>" title="<%= fac ? "Factura" : "Repuesto / trabajo" %>">
                    <img src="<%=ctx%>/INV_RepuestoFoto?id=<%=ft[0]%>&mini=1" loading="lazy" alt="" style="height:38px;width:auto;border-radius:6px;border:2px solid <%= fac ? "#fb6340" : "#e9ecef" %>">
                </a>
                <% } %>
            </td>
            <% if (gestionar) { %>
            <td class="text-end text-nowrap">
                <button type="button" class="btn btn-xs btn-outline-secondary py-1 mb-0 rp-costo" data-id="<%=idRep%>" data-actual="<%= costo == null ? "" : String.format(Locale.US, "%.2f", costo) %>" title="<%= costo == null ? "Poner costo" : "Corregir costo" %>"><i class="fas fa-dollar-sign"></i></button>
                <button type="button" class="btn btn-xs btn-outline-danger py-1 mb-0 rp-del" data-id="<%=idRep%>" title="Anular"><i class="fas fa-trash"></i></button>
            </td>
            <% } %>
        </tr>
    <% } %>
    </tbody>
</table>
</div>
<% } %>
