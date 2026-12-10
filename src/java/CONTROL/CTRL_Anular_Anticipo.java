package CONTROL;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * Anula el anticipo de Control que el propio usuario solicito. Solo si es suyo, esta PENDIENTE y el plazo de anticipos sigue vigente
 * (el dia de corte cuenta como habil, igual que al editar). Queda con ESTADO = 'ANULADO': no se paga, no cuenta como pendiente
 * (la persona puede volver a solicitar mientras el plazo siga abierto) y no sale en los listados ni PDF de Control.
 */
@WebServlet(name = "CTRL_Anular_Anticipo", urlPatterns = {"/CTRL_Anular_Anticipo"})
public class CTRL_Anular_Anticipo extends HttpServlet {

    private static void volver(HttpServletRequest req, HttpServletResponse resp, String param, String texto) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/Control/ADM_Solicitar_Anticipo.jsp?" + param + "=" + URLEncoder.encode(texto, "UTF-8"));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/Control/ADM_Solicitar_Anticipo.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/sesionExpirada.jsp");
            return;
        }
        if (!COMUN.PermisoHelper.tiene(session, "CONTROL_ACCESO")) {
            response.sendRedirect(request.getContextPath() + "/sesionInvalida.jsp");
            return;
        }
        int idUsuario, idAnticipo;
        try {
            idUsuario = Integer.parseInt(String.valueOf(session.getAttribute("cod")).trim());
            idAnticipo = Integer.parseInt(request.getParameter("id_ctrl_anticipo").trim());
        } catch (Exception e) {
            volver(request, response, "error", "Solicitud inválida.");
            return;
        }
        try (Connection cn = DriverManager.getConnection((String) session.getAttribute("ipDB"), (String) session.getAttribute("userDB"), (String) session.getAttribute("passDB"))) {
            // Plazo vigente: el dia de corte todavia cuenta (se compara solo la fecha)
            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT TRUNC(FECHA_CORTE) - TRUNC(SYSDATE) FROM (SELECT FECHA_CORTE FROM CTRL_FECHA_CORTE_ANTICIPO WHERE ESTADO = 'A' ORDER BY FECHA_CORTE DESC) WHERE ROWNUM = 1");
                 ResultSet rs = st.executeQuery()) {
                if (rs.next() && rs.getObject(1) != null && rs.getInt(1) < 0) {
                    volver(request, response, "error", "El plazo para modificar anticipos ya venció: no se puede anular.");
                    return;
                }
            }
            // Solo el propio anticipo y solo mientras esta PENDIENTE (el UPDATE condicionado evita carreras con el pago)
            int filas;
            try (PreparedStatement st = cn.prepareStatement(
                    "UPDATE CTRL_ANTICIPOS SET ESTADO = 'ANULADO' WHERE ID_CTRL_ANTICIPO = ? AND ID_USUARIO = ? AND ESTADO = 'PENDIENTE'")) {
                st.setInt(1, idAnticipo);
                st.setInt(2, idUsuario);
                filas = st.executeUpdate();
            }
            if (filas > 0) {
                try { COMUN.LogActividad.registrar(session, "CONTROL", "ANULAR", "Anuló su anticipo de Control #" + idAnticipo); } catch (Throwable t) { }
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
