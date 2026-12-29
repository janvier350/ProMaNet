package INVENTARIO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.sql.Blob;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Registra un repuesto o reparacion de un equipo (con fotos opcionales). Responde JSON {ok, id} o {ok:false, error}.
 * POST multipart: idEquipo, [idSoporte], fecha, tipo, descripcion, cantidad, [costo], [proveedor], [factura], [garantia],
 * [observaciones], fotoRepuesto (varias), fotoFactura (varias). Las fotos llegan ya reducidas por el navegador (JPEG).
 * Permiso: INVENTARIO_REPUESTOS_GESTIONAR.
 */
@WebServlet(name = "INV_RepuestoGuardar", urlPatterns = {"/INV_RepuestoGuardar"})
@MultipartConfig(maxFileSize = 6 * 1024 * 1024, maxRequestSize = 40 * 1024 * 1024)
public class INV_RepuestoGuardar extends HttpServlet {

    private static final int MAX_FOTOS = 8;
    private static final int MAX_BYTES_FOTO = 4 * 1024 * 1024;

    private static void responder(HttpServletResponse resp, int status, String json) throws IOException {
        resp.setStatus(status);
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.getWriter().write(json);
    }

    private static String error(String msg) { return "{\"ok\":false,\"error\":\"" + INV_RepuestoHelper.json(msg) + "\"}"; }

    private static String txt(HttpServletRequest r, String n, int max) {
        String v = r.getParameter(n);
        if (v == null) return null;
        v = v.trim();
        if (v.isEmpty()) return null;
        return v.length() > max ? v.substring(0, max) : v;
    }

    private static byte[] leer(Part p) throws IOException {
        try (InputStream in = p.getInputStream(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] b = new byte[8192]; int n;
            while ((n = in.read(b)) > 0) { out.write(b, 0, n); if (out.size() > MAX_BYTES_FOTO) return null; }
            return out.toByteArray();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) { responder(response, 401, error("Sesión expirada")); return; }
        if (!INV_RepuestoHelper.puedeGestionar(session)) { responder(response, 403, error("Sin permiso para registrar repuestos")); return; }

        // ---- validaciones ----
        int idEquipo; Integer idSoporte = null;
        try { idEquipo = Integer.parseInt(request.getParameter("idEquipo").trim()); } catch (Exception e) { responder(response, 200, error("Equipo inválido")); return; }
        try { String s = request.getParameter("idSoporte"); if (s != null && !s.trim().isEmpty()) idSoporte = Integer.parseInt(s.trim()); } catch (Exception e) { responder(response, 200, error("Ticket inválido")); return; }
        String tipo = txt(request, "tipo", 20);
        if (tipo == null || !INV_RepuestoHelper.TIPOS.contains(tipo)) { responder(response, 200, error("Elige el tipo de repuesto")); return; }
        String descripcion = txt(request, "descripcion", 300);
        if (descripcion == null || descripcion.length() < 3) { responder(response, 200, error("Describe el repuesto o la reparación")); return; }
        int cantidad;
        try { cantidad = Integer.parseInt(request.getParameter("cantidad").trim()); } catch (Exception e) { cantidad = 0; }
        if (cantidad < 1 || cantidad > 99) { responder(response, 200, error("La cantidad debe estar entre 1 y 99")); return; }
        BigDecimal costo = null;
        String cs = txt(request, "costo", 20);
        if (cs != null) {
            try { costo = new BigDecimal(cs.replace(',', '.')); } catch (Exception e) { responder(response, 200, error("El costo no es un número válido")); return; }
            if (costo.signum() < 0 || costo.compareTo(new BigDecimal("99999.99")) > 0) { responder(response, 200, error("El costo debe estar entre 0 y 99999.99")); return; }
            costo = costo.setScale(2, java.math.RoundingMode.HALF_UP);
        }
        LocalDate fecha, garantia = null;
        try { fecha = LocalDate.parse(request.getParameter("fecha").trim()); } catch (Exception e) { responder(response, 200, error("Fecha inválida")); return; }
        if (fecha.isAfter(LocalDate.now().plusDays(1))) { responder(response, 200, error("La fecha no puede ser futura")); return; }
        String gs = txt(request, "garantia", 12);
        if (gs != null) {
            try { garantia = LocalDate.parse(gs); } catch (Exception e) { responder(response, 200, error("Fecha de garantía inválida")); return; }
            if (garantia.isBefore(fecha)) { responder(response, 200, error("La garantía no puede terminar antes del cambio")); return; }
        }
        String proveedor = txt(request, "proveedor", 150), factura = txt(request, "factura", 60), obs = txt(request, "observaciones", 500);
        String deptoManual = txt(request, "departamento", 60);          // opcional: cargar el gasto a otro departamento
        String fichaNueva = txt(request, "fichaNueva", 50);             // opcional: nueva RAM / disco para la ficha del equipo (solo MEMORIA o DISCO)

        // ---- fotos (se leen antes de abrir la transaccion) ----
        List<Object[]> fotos = new ArrayList<>();   // {byte[], mime, nombre, etiqueta}
        try {
            for (Part p : request.getParts()) {
                String n = p.getName();
                if (!"fotoRepuesto".equals(n) && !"fotoFactura".equals(n)) continue;
                if (p.getSize() == 0) continue;
                if (fotos.size() >= MAX_FOTOS) { responder(response, 200, error("Máximo " + MAX_FOTOS + " fotos por registro")); return; }
                byte[] datos = leer(p);
                if (datos == null) { responder(response, 200, error("Una foto pesa más de 4 MB")); return; }
                String mime = COMUN.CumpleArte.detectarMime(datos);
                if (mime == null) { responder(response, 200, error("Solo se aceptan fotos PNG, JPG o GIF")); return; }
                String nombre = p.getSubmittedFileName();
                if (nombre != null && nombre.length() > 200) nombre = nombre.substring(0, 200);
                fotos.add(new Object[]{datos, mime, nombre, "fotoFactura".equals(n) ? "FACTURA" : "REPUESTO"});
            }
        } catch (Exception e) { responder(response, 200, error("No se pudieron leer las fotos: " + e.getMessage())); return; }

        int idUsr = -1;
        try { idUsr = Integer.parseInt(String.valueOf(session.getAttribute("cod")).trim()); } catch (Exception ignore) { }

        try (Connection cn = Servlets.Conexion.getConnection()) {
            if (cn == null) throw new Exception("Sin conexión a la base de datos");
            // equipo (y ticket) existen y coinciden
            try (PreparedStatement st = cn.prepareStatement("SELECT MARCA || ' ' || MODELO FROM INV_EQUIPOS WHERE IDINVEQUIPO = ?")) {
                st.setInt(1, idEquipo);
                try (ResultSet rs = st.executeQuery()) { if (!rs.next()) { responder(response, 200, error("El equipo no existe")); return; } }
            }
            if (idSoporte != null) {
                try (PreparedStatement st = cn.prepareStatement("SELECT IDEQUIPO FROM SOP_SOPORTE_CAB WHERE IDSOPORTE = ?")) {
                    st.setInt(1, idSoporte);
                    try (ResultSet rs = st.executeQuery()) {
                        if (!rs.next()) { responder(response, 200, error("El ticket no existe")); return; }
                        if (rs.getInt(1) != idEquipo) { responder(response, 200, error("El ticket no corresponde a este equipo")); return; }
                    }
                }
            }
            // A quien se carga el gasto (se fija ahora; ver INV_RepuestoHelper.centroCosto)
            String[] cc = INV_RepuestoHelper.centroCosto(cn, idEquipo, fecha);
            if (deptoManual != null) {
                try (PreparedStatement st = cn.prepareStatement("SELECT DEPARTAMENTO FROM ADM_DEPARTAMENTO WHERE UPPER(DEPARTAMENTO) = UPPER(?)")) {
                    st.setString(1, deptoManual);
                    try (ResultSet rs = st.executeQuery()) { if (!rs.next()) { responder(response, 200, error("El departamento elegido no existe")); return; } cc[1] = rs.getString(1); }
                }
            }
            // Ficha del equipo: se anota el valor anterior en las observaciones del repuesto
            String colFicha = "MEMORIA".equals(tipo) ? "RAM" : ("DISCO".equals(tipo) ? "HDD" : null);
            if (fichaNueva != null && colFicha != null) {
                String antes = null;
                try (PreparedStatement st = cn.prepareStatement("SELECT " + colFicha + " FROM INV_EQUIPOS WHERE IDINVEQUIPO = ?")) {
                    st.setInt(1, idEquipo);
                    try (ResultSet rs = st.executeQuery()) { if (rs.next()) antes = rs.getString(1); }
                }
                String nota = "Ficha del equipo: " + colFicha + " " + (antes == null || antes.trim().isEmpty() ? "(vacío)" : antes.trim()) + " → " + fichaNueva + ".";
                obs = (obs == null ? nota : nota + " " + obs);
                if (obs.length() > 500) obs = obs.substring(0, 500);
            } else { fichaNueva = null; }
            cn.setAutoCommit(false);
            int idRep = 0;
            try {
                for (int intento = 0; intento < 4 && idRep == 0; intento++) {
                    int nuevo;
                    try (PreparedStatement st = cn.prepareStatement("SELECT NVL(MAX(ID_REPUESTO),0)+1 FROM INV_REPUESTO"); ResultSet rs = st.executeQuery()) { rs.next(); nuevo = rs.getInt(1); }
                    try (PreparedStatement st = cn.prepareStatement(
                            "INSERT INTO INV_REPUESTO (ID_REPUESTO, IDINVEQUIPO, IDSOPORTE, FECHA, TIPO, DESCRIPCION, CANTIDAD, COSTO_UNITARIO, " +
                            "PROVEEDOR, NRO_FACTURA, GARANTIA_HASTA, OBSERVACIONES, ID_USUARIO_REGISTRA, ID_USUARIO_ASIGNADO, DEPARTAMENTO, EMPRESA) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)")) {
                        st.setInt(1, nuevo); st.setInt(2, idEquipo);
                        if (idSoporte == null) st.setNull(3, java.sql.Types.NUMERIC); else st.setInt(3, idSoporte);
                        st.setDate(4, Date.valueOf(fecha)); st.setString(5, tipo); st.setString(6, descripcion); st.setInt(7, cantidad);
                        if (costo == null) st.setNull(8, java.sql.Types.NUMERIC); else st.setBigDecimal(8, costo);
                        st.setString(9, proveedor); st.setString(10, factura);
                        if (garantia == null) st.setNull(11, java.sql.Types.DATE); else st.setDate(11, Date.valueOf(garantia));
                        st.setString(12, obs);
                        if (idUsr < 0) st.setNull(13, java.sql.Types.NUMERIC); else st.setInt(13, idUsr);
                        if (cc[0].isEmpty()) st.setNull(14, java.sql.Types.NUMERIC); else st.setInt(14, Integer.parseInt(cc[0]));
                        st.setString(15, cc[1]); st.setString(16, cc[2].isEmpty() ? null : cc[2]);
                        st.executeUpdate();
                        idRep = nuevo;
                    } catch (SQLException e) {
                        if (e.getErrorCode() != 1 || intento == 3) throw e;   // ORA-00001: otro usuario tomo ese numero a la vez; se reintenta
                    }
                }
                for (Object[] f : fotos) {
                    int idFoto;
                    try (PreparedStatement st = cn.prepareStatement("SELECT NVL(MAX(ID_FOTO),0)+1 FROM INV_REPUESTO_FOTO"); ResultSet rs = st.executeQuery()) { rs.next(); idFoto = rs.getInt(1); }
                    byte[] datos = (byte[]) f[0];
                    try (PreparedStatement st = cn.prepareStatement(
                            "INSERT INTO INV_REPUESTO_FOTO (ID_FOTO, ID_REPUESTO, ETIQUETA, FOTO, MIME, NOMBRE, BYTES) VALUES (?,?,?,EMPTY_BLOB(),?,?,?)")) {
                        st.setInt(1, idFoto); st.setInt(2, idRep); st.setString(3, (String) f[3]); st.setString(4, (String) f[1]); st.setString(5, (String) f[2]); st.setInt(6, datos.length);
                        st.executeUpdate();
                    }
                    try (PreparedStatement st = cn.prepareStatement("SELECT FOTO FROM INV_REPUESTO_FOTO WHERE ID_FOTO = ? FOR UPDATE")) {
                        st.setInt(1, idFoto);
                        try (ResultSet rs = st.executeQuery()) { if (!rs.next()) throw new Exception("No se pudo guardar una foto"); Blob b = rs.getBlob(1); b.setBytes(1, datos); }
                    }
                }
                if (fichaNueva != null) {
                    try (PreparedStatement st = cn.prepareStatement("UPDATE INV_EQUIPOS SET " + colFicha + " = ? WHERE IDINVEQUIPO = ?")) {
                        st.setString(1, fichaNueva); st.setInt(2, idEquipo); st.executeUpdate();
                    }
                }
                cn.commit();
            } catch (Exception e) { cn.rollback(); throw e; }
            finally { cn.setAutoCommit(true); }

            // Nota automatica en el ticket (no altera su estado); si falla no afecta el registro
            if (idSoporte != null) {
                try {
                    int idInc;
                    try (PreparedStatement st = cn.prepareStatement("SELECT NVL(MAX(ID_INCIDENCIA),0)+1 FROM SOP_SOPORTE_INCIDENCIA"); ResultSet rs = st.executeQuery()) { rs.next(); idInc = rs.getInt(1); }
                    String nota = "Repuesto registrado: " + INV_RepuestoHelper.etiquetaTipo(tipo) + " — " + descripcion + " (x" + cantidad + ")"
                            + (costo != null ? " · $" + costo.multiply(new BigDecimal(cantidad)).setScale(2, java.math.RoundingMode.HALF_UP).toPlainString() : " · costo pendiente");
                    if (nota.length() > 2000) nota = nota.substring(0, 2000);
                    try (PreparedStatement st = cn.prepareStatement(
                            "INSERT INTO SOP_SOPORTE_INCIDENCIA (ID_INCIDENCIA, IDSOPORTE, FECHA_HORA, ID_USUARIO, USUARIO_LOGIN, TIPO, DESCRIPCION) VALUES (?, ?, SYSDATE, ?, ?, 'NOTA', ?)")) {
                        st.setInt(1, idInc); st.setInt(2, idSoporte);
                        if (idUsr < 0) st.setNull(3, java.sql.Types.NUMERIC); else st.setInt(3, idUsr);
                        st.setString(4, String.valueOf(session.getAttribute("usuario"))); st.setString(5, nota);
                        st.executeUpdate();
                    }
                } catch (Exception ignore) { }
            }
            try { COMUN.LogActividad.registrar(request, "INVENTARIO", "REPUESTO", "Registró repuesto #" + idRep + " (" + tipo + ") del equipo #" + idEquipo + (idSoporte != null ? ", ticket #" + idSoporte : "")); } catch (Throwable ignore) { }
            responder(response, 200, "{\"ok\":true,\"id\":" + idRep + "}");
        } catch (Exception e) {
            e.printStackTrace();
            String m = String.valueOf(e.getMessage());
            responder(response, 200, error((m.contains("ORA-00942") || m.contains("ORA-00904")) ? "Faltan scripts por ejecutar en la base de datos (061 y 062)." : "No se pudo guardar el repuesto."));
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
