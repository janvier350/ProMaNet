package VACACIONES;

import COMUN.PermisoHelper;
import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Cambia las fechas de una solicitud de vacaciones PROPIA mientras siga en PENDIENTE_JEFE (el jefe directo todavia no la
 * aprobo ni la rechazo). Se vuelven a aplicar las mismas reglas que al crearla (dias habiles, factor de proporcionalidad,
 * solapamiento, saldo del periodo, ventana de vacaciones ya gozadas). Se conservan jefe, fecha de solicitud y si es anticipada.
 *
 * Truco de transaccion: la solicitud que se edita se marca CANCELADO SIN confirmar antes de validar, para que ni el chequeo de
 * solapamiento ni el calculo de saldo cuenten sus dias anteriores; si algo falla se hace rollback y queda como estaba.
 */
@WebServlet(name = "VAC_EditarSolicitud", urlPatterns = {"/VAC_EditarSolicitud"})
public class VAC_EditarSolicitud extends HttpServlet {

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
        LocalDate desde, hasta;
        try {
            idUsuario = Integer.parseInt(String.valueOf(session.getAttribute("cod")).trim());
            idSolicitud = Integer.parseInt(request.getParameter("idSolicitud").trim());
            desde = LocalDate.parse(request.getParameter("fechaDesde"));
            hasta = LocalDate.parse(request.getParameter("fechaHasta"));
        } catch (Exception e) {
            volver(request, response, "error", "Datos inválidos: revisa las fechas.");
            return;
        }
        if (hasta.isBefore(desde)) {
            volver(request, response, "error", "La fecha hasta no puede ser anterior a la fecha desde");
            return;
        }
        int diasHabiles = VAC_CalculoDias.contarDiasHabiles(desde, hasta);
        if (diasHabiles == 0) {
            volver(request, response, "error", "El rango no contiene días hábiles (lunes a viernes)");
            return;
        }
        BigDecimal diasEquivalentesBD = VAC_CalculoDias.equivalentes(diasHabiles);
        double diasEquivalentes = diasEquivalentesBD.doubleValue();
        boolean retroactiva = desde.isBefore(LocalDate.now());

        Connection cn = null;
        try {
            cn = Servlets.Conexion.getConnection();
            if (cn == null) throw new Exception("No se pudo conectar a la base de datos");
            cn.setAutoCommit(false);

            // La solicitud: propia y todavia pendiente del jefe (se bloquea la fila mientras se edita)
            boolean anticipada;
            LocalDate desdeAnt, hastaAnt;
            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT ESTADO, ANTICIPADA, FECHA_DESDE, FECHA_HASTA FROM VAC_SOLICITUD WHERE ID_SOLICITUD = ? AND ID_USUARIO = ? FOR UPDATE")) {
                st.setInt(1, idSolicitud);
                st.setInt(2, idUsuario);
                try (ResultSet rs = st.executeQuery()) {
                    if (!rs.next()) { cn.rollback(); volver(request, response, "error", "Solicitud no encontrada"); return; }
                    if (!"PENDIENTE_JEFE".equals(rs.getString(1))) {
                        cn.rollback();
                        volver(request, response, "error", "Solo se puede editar una solicitud que todavía no ha sido aprobada ni rechazada por tu jefe directo.");
                        return;
                    }
                    anticipada = "S".equals(rs.getString(2));
                    desdeAnt = rs.getDate(3).toLocalDate();
                    hastaAnt = rs.getDate(4).toLocalDate();
                }
            }
            if (desde.equals(desdeAnt) && hasta.equals(hastaAnt)) {
                cn.rollback();
                volver(request, response, "error", "Las fechas son las mismas: no hay nada que cambiar.");
                return;
            }

            if (retroactiva) {
                if (!VAC_RetroHelper.habilitadaPara(cn, idUsuario)) {
                    cn.rollback();
                    volver(request, response, "error", "No puedes solicitar vacaciones con fecha desde en el pasado");
                    return;
                }
                if (!hasta.isBefore(LocalDate.now())) {
                    cn.rollback();
                    volver(request, response, "error", "Para registrar vacaciones ya gozadas, ambas fechas deben ser anteriores a hoy");
                    return;
                }
            }

            // Se aparta esta solicitud (sin confirmar) para que no cuente en el solapamiento ni en el saldo
            try (PreparedStatement st = cn.prepareStatement("UPDATE VAC_SOLICITUD SET ESTADO = 'CANCELADO' WHERE ID_SOLICITUD = ?")) {
                st.setInt(1, idSolicitud);
                st.executeUpdate();
            }

            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT COUNT(*) FROM VAC_SOLICITUD WHERE ID_USUARIO = ? " +
                    "AND ESTADO NOT IN ('RECHAZADO_JEFE','RECHAZADO_ADMIN','CANCELADO') " +
                    "AND FECHA_DESDE <= ? AND FECHA_HASTA >= ?")) {
                st.setInt(1, idUsuario);
                st.setDate(2, Date.valueOf(hasta));
                st.setDate(3, Date.valueOf(desde));
                try (ResultSet rs = st.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        cn.rollback();
                        volver(request, response, "error", "Ya tienes otra solicitud registrada que se solapa con ese rango de fechas");
                        return;
                    }
                }
            }

            VAC_CalculoSaldo.Periodo periodoElegido = null;
            if (anticipada) {
                VAC_CalculoSaldo.Periodo pa = VAC_CalculoSaldo.calcularPeriodoAnticipo(cn, idUsuario);
                if (pa == null) { cn.rollback(); volver(request, response, "error", "No tienes fecha de ingreso configurada, contacta a Talento Humano"); return; }
                if (pa.diasDisponibles + 0.005 < diasEquivalentes) {
                    cn.rollback();
                    volver(request, response, "error", "El adelanto no puede superar los días que ganarías en ese periodo (máximo: " + String.format("%.2f", pa.diasDisponibles) + " días equivalentes, solicitaste " + String.format("%.2f", diasEquivalentes) + ")");
                    return;
                }
                periodoElegido = pa;
            } else {
                VAC_CalculoSaldo.Saldo saldo = VAC_CalculoSaldo.calcular(cn, idUsuario);
                double max = 0.0;
                for (VAC_CalculoSaldo.Periodo p : saldo.periodos) {
                    if (p.diasDisponibles > max) max = p.diasDisponibles;
                    if (p.diasDisponibles + 0.005 >= diasEquivalentes) { periodoElegido = p; break; }
                }
                if (periodoElegido == null) {
                    cn.rollback();
                    volver(request, response, "error", "No tienes suficientes días disponibles en un solo periodo (máximo disponible: " + String.format("%.2f", max) + " días equivalentes, solicitaste " + String.format("%.2f", diasEquivalentes) + " — " + diasHabiles + " hábil(es) x 1.3636).");
                    return;
                }
            }

            try (PreparedStatement st = cn.prepareStatement(
                    "UPDATE VAC_SOLICITUD SET NUM_PERIODO = ?, FECHA_DESDE = ?, FECHA_HASTA = ?, FECHA_REINCORPORACION = ?, DIAS_SOLICITADOS = ?, " +
                    "DIAS_HABILES_SOLICITADOS = ?, FACTOR_PROPORCIONALIDAD = ?, RETROACTIVA = ?, ESTADO = 'PENDIENTE_JEFE' WHERE ID_SOLICITUD = ? AND ID_USUARIO = ?")) {
                st.setInt(1, periodoElegido.numero);
                st.setDate(2, Date.valueOf(desde));
                st.setDate(3, Date.valueOf(hasta));
                st.setDate(4, Date.valueOf(hasta.plusDays(1)));
                st.setBigDecimal(5, diasEquivalentesBD);
                st.setInt(6, diasHabiles);
                st.setBigDecimal(7, VAC_CalculoDias.FACTOR_PROPORCIONALIDAD);
                st.setString(8, retroactiva ? "S" : "N");
                st.setInt(9, idSolicitud);
                st.setInt(10, idUsuario);
                st.executeUpdate();
            }
            cn.commit();
            try {
                COMUN.LogActividad.registrar(request, "VACACIONES", "EDITAR",
                        "Edito su solicitud de vacaciones #" + idSolicitud + ": " + desdeAnt + " a " + hastaAnt + " -> " + desde + " a " + hasta
                                + " (" + diasHabiles + " habiles = " + String.format("%.2f", diasEquivalentes) + " dias)");
            } catch (Throwable t) { }
            volver(request, response, "msj", "Solicitud actualizada: sigue pendiente de aprobación de tu jefe directo");
        } catch (Exception e) {
            if (cn != null) try { cn.rollback(); } catch (Exception ex) { }
            e.printStackTrace();
            volver(request, response, "error", "Error al actualizar la solicitud");
        } finally {
            try { if (cn != null) cn.close(); } catch (Exception e2) { }
        }
    }
}
