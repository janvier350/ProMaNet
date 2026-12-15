package VACACIONES;

import COMUN.PermisoHelper;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Cancela una solicitud de vacaciones PROPIA mientras siga en PENDIENTE_JEFE (el jefe directo todavia no la aprobo ni la rechazo).
 * Queda con ESTADO = 'CANCELADO': sus dias vuelven al saldo (el calculo de saldo y el de solapamiento ya excluyen CANCELADO), deja de
 * aparecerle al jefe en sus pendientes y no cuenta en calendarios ni estadisticas. El UPDATE esta condicionado al estado y al duenio,
 * asi que si el jefe la aprueba justo antes, no se cancela.
 */
@WebServlet(name = "VAC_CancelarSolicitud", urlPatterns = {"/VAC_CancelarSolicitud"})
public class VAC_CancelarSolicitud extends HttpServlet {

    private static void volver(HttpServletRequest req, HttpServletResponse resp, String param, String texto) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/Vacaciones/VAC_MiSaldo.jsp?" + param + "=" + URLEncoder.encode(texto, "UTF-8"));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/Vacaciones/VAC_MiSaldo.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/sesionExpirada.jsp");
            return;
        }
        if (!PermisoHelper.tiene(session, "VACACIONES_SOLICITAR")) {
            response.sendRedirect(request.getContextPath() + "/sesionInvalida.jsp");
            return;
        }
        int idUsuario, idSolicitud;
        try {
            idUsuario = Integer.parseInt(String.valueOf(session.getAttribute("cod")).trim());
            idSolicitud = Integer.parseInt(request.getParameter("idSolicitud").trim());
        } catch (Exception e) {
            volver(request, response, "error", "Solicitud inválida.");
            return;
        }
        try (Connection cn = Servlets.Conexion.getConnection()) {
            if (cn == null) throw new Exception("Sin conexión");
            int filas;
            try (PreparedStatement st = cn.prepareStatement(
                    "UPDATE VAC_SOLICITUD SET ESTADO = 'CANCELADO' WHERE ID_SOLICITUD = ? AND ID_USUARIO = ? AND ESTADO = 'PENDIENTE_JEFE'")) {
                st.setInt(1, idSolicitud);
                st.setInt(2, idUsuario);
                filas = st.executeUpdate();
            }
            if (filas > 0) {
                try { COMUN.LogActividad.registrar(request, "VACACIONES", "CANCELAR", "Canceló su solicitud de vacaciones #" + idSolicitud); } catch (Throwable t) { }
                volver(request, response, "msj", "Solicitud cancelada: tus días vuelven a tu saldo");
            } else {
                volver(request, response, "error", "No se pudo cancelar: la solicitud no es tuya o tu jefe directo ya la aprobó o rechazó.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            volver(request, response, "error", "No se pudo cancelar la solicitud. Intenta de nuevo.");
        }
    }
}
