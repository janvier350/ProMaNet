package INVENTARIO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Blob;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/** Sirve una foto de un repuesto (?id=ID_FOTO, &mini=1 para miniatura). Permiso: INVENTARIO_REPUESTOS_VER. */
@WebServlet(name = "INV_RepuestoFoto", urlPatterns = {"/INV_RepuestoFoto"})
public class INV_RepuestoFoto extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) { response.setStatus(401); return; }
        if (!INV_RepuestoHelper.puedeVer(session)) { response.setStatus(403); return; }
        int id;
        try { id = Integer.parseInt(request.getParameter("id").trim()); } catch (Exception e) { response.setStatus(400); return; }
        try (Connection cn = Servlets.Conexion.getConnection()) {
            if (cn == null) { response.setStatus(500); return; }
            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT f.FOTO, f.MIME FROM INV_REPUESTO_FOTO f JOIN INV_REPUESTO r ON r.ID_REPUESTO = f.ID_REPUESTO WHERE f.ID_FOTO = ? AND r.ESTADO = 'A'")) {
                st.setInt(1, id);
                try (ResultSet rs = st.executeQuery()) {
                    if (!rs.next()) { response.setStatus(404); return; }
                    Blob b = rs.getBlob(1);
                    byte[] datos = b.getBytes(1, (int) b.length());
                    String mime = rs.getString(2);
                    if ("1".equals(request.getParameter("mini"))) {
                        byte[] m = COMUN.CumpleArte.miniatura(datos, 220);
                        if (m != null) { datos = m; mime = "image/jpeg"; }
                    }
                    response.setContentType(mime == null ? "application/octet-stream" : mime);
                    response.setHeader("Cache-Control", "private, max-age=86400");   // la foto de un registro no cambia
                    response.setContentLength(datos.length);
                    response.getOutputStream().write(datos);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
        }
    }
}
