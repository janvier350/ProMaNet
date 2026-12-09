<%--
    Document   : VAC_Cumpleanos
    Dia y mes de cumpleanos por usuario (sin anio). Alimenta la tarjeta "Cumpleanos" del dashboard.
    Permiso: VACACIONES_CONFIGURAR (o CUMPLE_ARTE_GESTIONAR para Marketing/Tecnologia, que ven a todos). Cada gestor ve a los empleados de su grupo; el administrador global, a todos.
--%>
<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%!
    private static String esc(String s) { return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;"); }
    private static final String[] MESES = {"Enero","Febrero","Marzo","Abril","Mayo","Junio","Julio","Agosto","Septiembre","Octubre","Noviembre","Diciembre"};
%>
<%
    if (session.getAttribute("usuario") == null || session.isNew()) { response.sendRedirect("../sesionExpirada.jsp"); return; }
    // Marketing / Tecnologia (CUMPLE_ARTE_GESTIONAR) ven a todos los empleados; los gestores de vacaciones, solo a su grupo.
    boolean cumpleTodos = COMUN.PermisoHelper.tiene(session, "CUMPLE_ARTE_GESTIONAR");
    if (!cumpleTodos && !COMUN.PermisoHelper.tiene(session, "VACACIONES_CONFIGURAR")) { response.sendRedirect("../sesionInvalida.jsp"); return; }
    boolean verVacaciones = COMUN.PermisoHelper.tiene(session, "VACACIONES_CONFIGURAR");
    request.setCharacterEncoding("UTF-8");
    String msg = null, err = null;

    try (Connection cn = Servlets.Conexion.getConnection()) {
        // Empleados activos dentro del alcance del usuario (la misma regla de grupos de vacaciones).
        String sqlLista = "SELECT u.IDUSUARIO, u.NOMBRE || ' ' || u.APELLIDOS, d.DEPARTAMENTO, c.MES, c.DIA FROM USUARIO u " +
                "LEFT JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = u.ID_ADM_DEPARTAMENTO " +
                "LEFT JOIN VAC_CONFIG_USUARIO vc ON vc.ID_USUARIO = u.IDUSUARIO " +
                "LEFT JOIN USUARIO_CUMPLE c ON c.ID_USUARIO = u.IDUSUARIO " +
                "WHERE u.ESTADO = 'a' " + (cumpleTodos ? "" : VACACIONES.VAC_Alcance.filtroSql(session, cn, "vc.ID_GRUPO")) +
                "ORDER BY u.APELLIDOS, u.NOMBRE";
        List<Object[]> lista = new ArrayList<>();
        try (PreparedStatement st = cn.prepareStatement(sqlLista); ResultSet rs = st.executeQuery()) {
            while (rs.next()) lista.add(new Object[]{rs.getInt(1), rs.getString(2), rs.getString(3), rs.getObject(4) == null ? 0 : rs.getInt(4), rs.getObject(5) == null ? 0 : rs.getInt(5)});
        }

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            int guardados = 0, quitados = 0;
            cn.setAutoCommit(false);
            try {
                for (Object[] u : lista) {
                    int id = (Integer) u[0];
                    String ms = request.getParameter("mes_" + id), ds = request.getParameter("dia_" + id);
                    if (ms == null || ds == null) continue;
                    int mes = ms.isEmpty() ? 0 : Integer.parseInt(ms), dia = ds.isEmpty() ? 0 : Integer.parseInt(ds);
                    if (mes == 0 && dia == 0) {
                        if ((Integer) u[3] != 0) {
                            try (PreparedStatement st = cn.prepareStatement("DELETE FROM USUARIO_CUMPLE WHERE ID_USUARIO = ?")) { st.setInt(1, id); st.executeUpdate(); quitados++; }
                        }
                    } else if (mes >= 1 && mes <= 12 && dia >= 1 && dia <= 31) {
                        if (mes == (Integer) u[3] && dia == (Integer) u[4]) continue;   // sin cambios
                        try (PreparedStatement st = cn.prepareStatement(
                                "MERGE INTO USUARIO_CUMPLE c USING (SELECT ? AS ID FROM DUAL) s ON (c.ID_USUARIO = s.ID) " +
                                "WHEN MATCHED THEN UPDATE SET c.MES = ?, c.DIA = ? WHEN NOT MATCHED THEN INSERT (ID_USUARIO, MES, DIA) VALUES (?, ?, ?)")) {
                            st.setInt(1, id); st.setInt(2, mes); st.setInt(3, dia); st.setInt(4, id); st.setInt(5, mes); st.setInt(6, dia);
                            st.executeUpdate(); guardados++;
                        }
                    } else { throw new Exception("Falta el mes o el día de " + u[1]); }
                }
                cn.commit();
                msg = "Cambios guardados: " + guardados + " actualizados, " + quitados + " quitados.";
            } catch (Exception ex) { cn.rollback(); err = "No se guardó: " + ex.getMessage(); }
            finally { cn.setAutoCommit(true); }
            if (err == null) {   // recargar con lo nuevo
                lista.clear();
                try (PreparedStatement st = cn.prepareStatement(sqlLista); ResultSet rs = st.executeQuery()) {
                    while (rs.next()) lista.add(new Object[]{rs.getInt(1), rs.getString(2), rs.getString(3), rs.getObject(4) == null ? 0 : rs.getInt(4), rs.getObject(5) == null ? 0 : rs.getInt(5)});
                }
                COMUN.LogActividad.registrar(request, "VACACIONES", "ACTUALIZAR", "Actualizo cumpleanos de empleados");
            }
        }
        int sin = 0; for (Object[] u : lista) if ((Integer) u[3] == 0) sin++;
        // Arte de felicitacion: quienes lo tienen y proximos envios (si todavia no se ejecuto el script 057, se avisa y el resto sigue funcionando)
        java.util.Set<Integer> conArte = new java.util.HashSet<>();
        java.util.Map<Integer, String> verArte = new java.util.HashMap<>();
        java.util.List<COMUN.CumpleEnvio.Item> proximos = new ArrayList<>();
        String errArte = null;
        try {
            conArte = COMUN.CumpleArte.idsConArte(cn);
            verArte = COMUN.CumpleArte.versionesArte(cn);
            java.util.Set<Integer> visibles = new java.util.HashSet<>(); for (Object[] u : lista) visibles.add((Integer) u[0]);
            for (COMUN.CumpleEnvio.Item it : COMUN.CumpleEnvio.proximos(cn, java.time.LocalDate.now(), 21)) if (visibles.contains(it.idUsuario)) proximos.add(it);
        } catch (Exception exArte) { exArte.printStackTrace(); errArte = "No se pudo leer el arte de cumplea\u00f1os. \u00bfSe ejecut\u00f3 el script 057? (" + exArte.getMessage() + ")"; }
        java.time.format.DateTimeFormatter fEnvio = java.time.format.DateTimeFormatter.ofPattern("EEE dd/MM", new java.util.Locale("es", "EC"));
%>
<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Cumplea&ntilde;os</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
</head>
<body class="bg-light"><div class="container py-4" style="max-width:1100px">
<% if (verVacaciones) { %><a href="VAC_Dashboard.jsp" class="small">&larr; Volver a Vacaciones</a>
<% } else { %><a href="../Proyectos/PRO_Dashboard.jsp" class="small">&larr; Volver a Mi d&iacute;a</a><% } %>
<h4 class="mt-2">Cumplea&ntilde;os de los empleados</h4>
<p class="text-muted">D&iacute;a y mes (sin a&ntilde;o). Todos los usuarios ven en su dashboard los cumplea&ntilde;os de los pr&oacute;ximos 30 d&iacute;as. Para dejar a alguien sin cumplea&ntilde;os, deja ambos campos vac&iacute;os.
Sin fecha: <b><%= sin %></b> de <%= lista.size() %>.</p>
<% if (errArte != null) { %><div class="alert alert-danger py-2"><%= esc(errArte) %></div><% } %>
<div class="card mb-3"><div class="card-body py-3">
  <h6 class="mb-2">Felicitaci&oacute;n por correo con el arte de cada persona</h6>
  <ul class="small mb-2">
    <li>Env&iacute;o autom&aacute;tico (<code>cumple.envio</code>): <b class="<%= Servlets.MailConfig.CUMPLE_ENVIO ? "text-success" : "text-secondary" %>"><%= Servlets.MailConfig.CUMPLE_ENVIO ? "ENCENDIDO desde las " + Servlets.MailConfig.CUMPLE_HORA + ":00" : "apagado en este servidor" %></b>
        &middot; correo (SMTP): <b class="<%= Servlets.MailConfig.SMTP_HABILITADO ? "text-success" : "text-danger" %>"><%= Servlets.MailConfig.SMTP_HABILITADO ? "habilitado" : "deshabilitado" %></b>
        <% if (!Servlets.MailConfig.CUMPLE_AVISO_PRUEBA.isEmpty()) { %> &middot; <b class="text-danger">MODO PRUEBA: todo va solo a <%= esc(Servlets.MailConfig.CUMPLE_AVISO_PRUEBA) %></b><% } %></li>
    <li>Sale el d&iacute;a del cumplea&ntilde;os (si cae s&aacute;bado, el viernes; si cae domingo, el lunes) y llega a todos los usuarios activos con correo.</li>
  </ul>
  <% if (proximos.isEmpty()) { %><p class="small text-muted mb-0">No hay felicitaciones por enviar en los pr&oacute;ximos 21 d&iacute;as.</p><% } else { %>
  <div class="small fw-bold mb-1">Pr&oacute;ximos env&iacute;os (21 d&iacute;as)</div>
  <% for (COMUN.CumpleEnvio.Item it : proximos) { %>
    <div class="small"><%= fEnvio.format(it.envio) %> &middot; <%= esc(it.nombre) %> <span class="text-muted">(cumple <%= it.cumple.getDayOfMonth() %>/<%= it.cumple.getMonthValue() %>)</span>
      <% if (it.yaEnviado) { %><span class="badge bg-success">enviado</span><% } else if (it.tieneArte) { %><span class="badge bg-primary">listo</span><% } else { %><span class="badge bg-danger">SIN ARTE: no se enviar&aacute;</span><% } %></div>
  <% } } %>
</div></div>
<% if (msg != null) { %><div class="alert alert-success py-2"><%= esc(msg) %></div><% } %>
<% if (err != null) { %><div class="alert alert-danger py-2"><%= esc(err) %></div><% } %>
<form method="post">
<div class="card"><div class="card-body p-2"><div class="table-responsive"><table class="table table-sm align-middle mb-0">
<thead><tr><th>Empleado</th><th>Departamento</th><th style="width:150px">Mes</th><th style="width:80px">D&iacute;a</th><th style="width:330px">Arte de felicitaci&oacute;n</th></tr></thead><tbody>
<% for (Object[] u : lista) { int id = (Integer) u[0]; int m = (Integer) u[3], d = (Integer) u[4]; %>
<tr class="<%= m == 0 ? "table-warning" : "" %>"><td><%= esc((String) u[1]) %></td><td class="small text-muted"><%= esc((String) u[2]) %></td>
<td><select name="mes_<%= id %>" class="form-select form-select-sm"><option value=""></option>
<% for (int i = 1; i <= 12; i++) { %><option value="<%= i %>" <%= i == m ? "selected" : "" %>><%= MESES[i - 1] %></option><% } %></select></td>
<td><select name="dia_<%= id %>" class="form-select form-select-sm"><option value=""></option>
<% for (int i = 1; i <= 31; i++) { %><option value="<%= i %>" <%= i == d ? "selected" : "" %>><%= i %></option><% } %></select></td>
<td class="arte-celda" data-id="<%= id %>">
  <% boolean tiene = conArte.contains(id); %>
  <% if (tiene) { %><img src="../ArteCumple?id=<%= id %>&mini=1&v=<%= verArte.get(id) %>" loading="lazy" class="arte-vista border rounded me-1" style="height:46px;vertical-align:middle" alt=""><% } %>
  <span class="arte-estado small <%= tiene ? "text-success" : "text-danger" %>"><%= tiene ? "Con arte" : "Sin arte" %></span>
  <label class="btn btn-sm btn-outline-primary mb-0 ms-1">Subir<input type="file" class="d-none arte-archivo" accept="image/png,image/jpeg,image/gif,image/webp"></label>
  <% if (tiene) { %><button type="button" class="btn btn-sm btn-outline-secondary arte-probar" title="Env&iacute;a este arte solo a tu correo">Probar</button>
  <button type="button" class="btn btn-sm btn-link text-danger arte-quitar p-0 ms-1">Quitar</button><% } %>
</td></tr>
<% } %></tbody></table></div></div></div>
<div class="mt-3 text-end"><button class="btn btn-primary">Guardar cambios</button></div>
</form>
<script src="../assets/js/arte-cumple.js"></script>
<script>
ArteCumple.base = '../';
function estadoCelda(td, txt, ok) { var e = td.querySelector('.arte-estado'); e.textContent = txt; e.className = 'arte-estado small ' + (ok ? 'text-success' : 'text-danger'); }
document.querySelectorAll('.arte-celda').forEach(function (td) {
    var id = td.getAttribute('data-id');
    td.querySelector('.arte-archivo').addEventListener('change', function () {
        var inp = this; if (!inp.files.length) return;
        estadoCelda(td, 'Subiendo...', true);
        ArteCumple.subir(inp.files[0], id).then(function (r) {
            inp.value = '';
            if (r.ok) { location.reload(); } else { estadoCelda(td, r.error, false); }
        });
    });
    var pr = td.querySelector('.arte-probar');
    if (pr) pr.addEventListener('click', function () {
        pr.disabled = true; estadoCelda(td, 'Enviando prueba...', true);
        ArteCumple.prueba(id).then(function (r) { pr.disabled = false; estadoCelda(td, r.ok ? r.msg : r.error, r.ok); });
    });
    var qt = td.querySelector('.arte-quitar');
    if (qt) qt.addEventListener('click', function () {
        if (!confirm('\u00bfQuitar el arte de esta persona? No se enviar\u00e1 su felicitaci\u00f3n hasta cargar otro.')) return;
        ArteCumple.quitar(id).then(function (r) { if (r.ok) location.reload(); else estadoCelda(td, r.error, false); });
    });
});
</script>
</div></body></html>
<%
    } catch (Exception e) {
        e.printStackTrace();
        out.println("<div style='font-family:sans-serif;padding:20px'>No se pudo cargar. &iquest;Se ejecut&oacute; el script 051 (tabla USUARIO_CUMPLE)? Detalle: " + esc(String.valueOf(e.getMessage())) + "</div>");
    }
%>
