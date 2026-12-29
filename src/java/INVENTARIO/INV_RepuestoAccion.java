package INVENTARIO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;

/**
 * Acciones sobre un repuesto ya registrado. Responde JSON. Permiso: INVENTARIO_REPUESTOS_GESTIONAR.
 *   accion=COSTO     id, costo   -> completa o corrige el costo unitario
 *   accion=VALOR_EQUIPO  id (= equipo), valor -> precio de compra del equipo (vacio lo borra)
 *   accion=ELIMINAR  id          -> lo anula (ESTADO 'X'); no se borra, queda para auditoria
 */
@WebServlet(name = "INV_RepuestoAccion", urlPatterns = {"/INV_RepuestoAccion"})
public class INV_RepuestoAccion extends HttpServlet {

    private static void responder(HttpServletResponse resp, int status, boolean ok, String msg) throws IOException {
        resp.setStatus(status);
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.getWriter().write("{\"ok\":" + ok + (msg == null ? "" : ",\"error\":\"" + INV_RepuestoHelper.json(msg) + "\"") + "}");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) { responder(response, 401, false, "Sesión expirada"); return; }
        if (!INV_RepuestoHelper.puedeGestionar(session)) { responder(response, 403, false, "Sin permiso"); return; }
        int id;
        try { id = Integer.parseInt(request.getParameter("id").trim()); } catch (Exception e) { responder(response, 200, false, "Registro inválido"); return; }
        String accion = String.valueOf(request.getParameter("accion"));
        try (Connection cn = Servlets.Conexion.getConnection()) {
            if (cn == null) throw new Exception("Sin conexión");
            int filas;
            if ("COSTO".equals(accion)) {
                BigDecimal costo;
                try {
                    costo = new BigDecimal(request.getParameter("costo").trim().replace(',', '.'));
                    if (costo.signum() < 0 || costo.compareTo(new BigDecimal("99999.99")) > 0) throw new Exception();
                    costo = costo.setScale(2, java.math.RoundingMode.HALF_UP);
                } catch (Exception e) { responder(response, 200, false, "El costo no es válido (0 a 99999.99)"); return; }
                try (PreparedStatement st = cn.prepareStatement("UPDATE INV_REPUESTO SET COSTO_UNITARIO = ? WHERE ID_REPUESTO = ? AND ESTADO = 'A'")) {
                    st.setBigDecimal(1, costo); st.setInt(2, id); filas = st.executeUpdate();
                }
                if (filas > 0) { try { COMUN.LogActividad.registrar(request, "INVENTARIO", "REPUESTO", "Costo del repuesto #" + id + " = $" + costo.toPlainString() + " (unitario)"); } catch (Throwable ignore) { } }
            } else if ("VALOR_EQUIPO".equals(accion)) {
                // id = IDINVEQUIPO: precio de compra del equipo, para la alerta "reparar o reponer"
                BigDecimal valor;
                try {
                    String vs = request.getParameter("valor").trim();
                    valor = vs.isEmpty() ? null : new BigDecimal(vs.replace(',', '.'));
                    if (valor != null && (valor.signum() < 0 || valor.compareTo(new BigDecimal("99999.99")) > 0)) throw new Exception();
                    if (valor != null) valor = valor.setScale(2, java.math.RoundingMode.HALF_UP);
                } catch (Exception e) { responder(response, 200, false, "El valor no es válido (0 a 99999.99)"); return; }
                try (PreparedStatement st = cn.prepareStatement("UPDATE INV_EQUIPOS SET VALOR_COMPRA = ? WHERE IDINVEQUIPO = ?")) {
                    if (valor == null) st.setNull(1, java.sql.Types.NUMERIC); else st.setBigDecimal(1, valor);
                    st.setInt(2, id); filas = st.executeUpdate();
                }
                if (filas > 0) { try { COMUN.LogActividad.registrar(request, "INVENTARIO", "REPUESTO", "Valor de compra del equipo #" + id + " = " + (valor == null ? "(vacío)" : "$" + valor.toPlainString())); } catch (Throwable ignore) { } }
            } else if ("ELIMINAR".equals(accion)) {
                try (PreparedStatement st = cn.prepareStatement("UPDATE INV_REPUESTO SET ESTADO = 'X' WHERE ID_REPUESTO = ? AND ESTADO = 'A'")) {
                    st.setInt(1, id); filas = st.executeUpdate();
                }
                if (filas > 0) { try { COMUN.LogActividad.registrar(request, "INVENTARIO", "REPUESTO", "Anuló el repuesto #" + id); } catch (Throwable ignore) { } }
            } else { responder(response, 200, false, "Acción desconocida"); return; }
            if (filas == 0) { responder(response, 200, false, "El registro no existe o ya estaba anulado"); return; }
            responder(response, 200, true, null);
        } catch (Exception e) {
            e.printStackTrace();
            responder(response, 200, false, "No se pudo completar la acción");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
