package AUDITORIA;

import COMUN.PermisoHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * Anula el anticipo de Auditoria que el propio ejecutivo solicito. Solo si es suyo, esta PENDIENTE y el plazo sigue vigente (el dia
 * de corte cuenta como habil). Queda con ESTADO = 'ANULADO': no se paga, no cuenta como pendiente (puede volver a solicitar mientras el
 * plazo siga abierto) y no sale en el panel, el reporte ni el comprobante.
 */
@WebServlet(name = "AUD_AnularAnticipo", urlPatterns = {"/AUD_AnularAnticipo"})
public class AUD_AnularAnticipo extends HttpServlet {

    private static void volver(HttpServletRequest req, HttpServletResponse resp, String param, String texto) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/Auditoria/AUD_SolicitarAnticipo.jsp?" + param + "=" + URLEncoder.encode(texto, "UTF-8"));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/Auditoria/AUD_SolicitarAnticipo.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/sesionExpirada.jsp");
            return;
        }
        if (!PermisoHelper.tiene(session, "ANTICIPOS_AUD_ACCESO")) {
            response.sendRedirect(request.getContextPath() + "/sesionInvalida.jsp");
            return;
        }
        int idUsuario, idAnticipo;
        try {
            idUsuario = Integer.parseInt(String.valueOf(session.getAttribute("cod")).trim());
            idAnticipo = Integer.parseInt(request.getParameter("idAnticipo").trim());
        } catch (Exception e) {
            volver(request, response, "error", "Solicitud inválida.");
            return;
        }
        try (Connection cn = Servlets.Conexion.getConnection()) {
            if (cn == null) throw new Exception("Sin conexión");
            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT TRUNC(FECHA_CORTE) - TRUNC(SYSDATE) FROM (SELECT FECHA_CORTE FROM AUD_FECHA_CORTE_ANTICIPO WHERE ESTADO = 'A' ORDER BY FECHA_CORTE DESC) WHERE ROWNUM = 1");
                 ResultSet rs = st.executeQuery()) {
                if (rs.next() && rs.getObject(1) != null && rs.getInt(1) < 0) {
                    volver(request, response, "error", "El plazo para modificar anticipos ya venció: no se puede anular.");
                    return;
                }
            }
            int filas;
            try (PreparedStatement st = cn.prepareStatement(
                    "UPDATE AUD_ANTICIPOS SET ESTADO = 'ANULADO' WHERE ID_AUD_ANTICIPO = ? AND ID_USUARIO = ? AND ESTADO = 'PENDIENTE'")) {
                st.setInt(1, idAnticipo);
                st.setInt(2, idUsuario);
                filas = st.executeUpdate();
            }
            if (filas > 0) {
                try { COMUN.LogActividad.registrar(request, "ANTICIPOS", "ANULAR", "Anuló su solicitud de anticipo de Auditoría #" + idAnticipo); } catch (Throwable t) { }
                volver(request, response, "msj", "Anticipo anulado correctamente");
            } else {
                volver(request, response, "error", "No se pudo anular: el anticipo no es tuyo o ya no está pendiente (por ejemplo, ya fue pagado).");
            }
        } catch (Exception e) {
            e.printStackTrace();
            volver(request, response, "error", "No se pudo anular el anticipo. Intenta de nuevo.");
        }
    }
}
