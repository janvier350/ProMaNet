package COMUN;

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
import java.sql.Connection;
import org.json.JSONObject;

/**
 * Arte y fecha de cumpleanos de los usuarios (ver COMUN.CumpleArte).
 *   GET  ?id=N      -> la imagen del usuario N          ?temp=1 -> la imagen subida en esta sesion para un usuario aun no creado
 *   GET  ?info=N    -> JSON {mes, dia, tiene, bytes}
 *   POST multipart  archivo [+ idUsuario]  -> guarda el arte del usuario; sin idUsuario queda temporal en la sesion (alta de usuario)
 *   POST accion=cumple (idUsuario, mes, dia) | quitar (idUsuario) | quitarTemp | prueba (idUsuario: envia el arte solo al correo de quien pide)
 * Permiso: USUARIOS_GESTIONAR, CUMPLE_ARTE_GESTIONAR (Marketing/Tecnologia, todos los empleados), o VACACIONES_CONFIGURAR sobre empleados de su grupo (como Vacaciones > Cumpleanos).
 */
@WebServlet(name = "ArteCumple", urlPatterns = {"/ArteCumple"})
@MultipartConfig(maxFileSize = 8 * 1024 * 1024, maxRequestSize = 9 * 1024 * 1024)
public class ArteCumpleServlet extends HttpServlet {

    static final String SESION_TEMP = "arteCumpleTemp";

    private static boolean puede(HttpSession s, Connection cn, Integer idUsuario) {
        if (PermisoHelper.tiene(s, "USUARIOS_GESTIONAR") || PermisoHelper.tiene(s, "CUMPLE_ARTE_GESTIONAR")) return true;
        if (idUsuario == null) return false;
        return PermisoHelper.tiene(s, "VACACIONES_CONFIGURAR") && VACACIONES.VAC_Alcance.puedeSobre(s, cn, idUsuario);
    }

    private static Integer entero(String v) { try { return v == null || v.trim().isEmpty() ? null : Integer.valueOf(v.trim()); } catch (Exception e) { return null; } }

    private static void json(HttpServletResponse resp, JSONObject o) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.getWriter().write(o.toString());
    }

    private static HttpSession sesion(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuario") == null) { resp.setStatus(401); json(resp, new JSONObject().put("ok", false).put("error", "Sesión expirada")); return null; }
        return s;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = sesion(req, resp);
        if (s == null) return;
        try (Connection cn = Servlets.Conexion.getConnection()) {
            if ("1".equals(req.getParameter("temp"))) {
                Object[] t = (Object[]) s.getAttribute(SESION_TEMP);
                if (t == null || !PermisoHelper.tiene(s, "USUARIOS_GESTIONAR")) { resp.setStatus(404); return; }
                servir(resp, (byte[]) t[0], CumpleArte.detectarMime((byte[]) t[0]));
                return;
            }
            Integer info = entero(req.getParameter("info")), id = entero(req.getParameter("id"));
            Integer objetivo = info != null ? info : id;
            // "hoy=1": cualquier usuario con sesion puede ver el arte de quien se felicita HOY (pop-up de Mi dia); el resto, solo quien lo gestiona
            boolean deHoy = objetivo != null && info == null && "1".equals(req.getParameter("hoy"))
                    && CumpleEnvio.anioEnvioHoy(cn, objetivo, java.time.LocalDate.now()) != null;
            if (objetivo == null || !(deHoy || puede(s, cn, objetivo))) { resp.setStatus(403); return; }
            if (info != null) {
                int[] c = CumpleArte.cumpleDe(cn, info);
                Object[] a = CumpleArte.cargarArte(cn, info);
                json(resp, new JSONObject().put("ok", true).put("mes", c == null ? 0 : c[0]).put("dia", c == null ? 0 : c[1]).put("tiene", a != null).put("bytes", a == null ? 0 : ((byte[]) a[0]).length));
                return;
            }
            Object[] a = CumpleArte.cargarArte(cn, id);
            if (a == null) { resp.setStatus(404); return; }
            if ("1".equals(req.getParameter("mini"))) {   // miniatura liviana para listados; la direccion lleva ?v=<fecha de carga>, asi que se puede guardar en cache
                byte[] m = CumpleArte.miniatura((byte[]) a[0], 120);
                if (m != null) {
                    resp.setContentType("image/jpeg");
                    resp.setHeader("Cache-Control", "private, max-age=86400");
                    resp.setContentLength(m.length);
                    resp.getOutputStream().write(m);
                    return;
                }
            }
            servir(resp, (byte[]) a[0], (String) a[1]);
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(500);
        }
    }

    private static void servir(HttpServletResponse resp, byte[] datos, String mime) throws IOException {
        resp.setContentType(mime == null ? "application/octet-stream" : mime);
        resp.setHeader("Cache-Control", "private, no-cache");
        resp.setContentLength(datos.length);
        resp.getOutputStream().write(datos);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = sesion(req, resp);
        if (s == null) return;
        int yo;
        try { yo = Integer.parseInt(((String) s.getAttribute("cod")).trim()); } catch (Exception e) { resp.setStatus(403); json(resp, new JSONObject().put("ok", false).put("error", "Sesión no válida")); return; }
        String ct = req.getContentType();
        try (Connection cn = Servlets.Conexion.getConnection()) {
            if (ct != null && ct.toLowerCase().startsWith("multipart/")) {
                Part p = req.getPart("archivo");
                if (p == null || p.getSize() <= 0) throw new IllegalArgumentException("Elige una imagen.");
                if (p.getSize() > CumpleArte.MAX_BYTES) throw new IllegalArgumentException("La imagen pesa más de 6 MB.");
                byte[] datos = leer(p.getInputStream());
                if (CumpleArte.detectarMime(datos) == null) throw new IllegalArgumentException("El archivo no es una imagen PNG, JPG o GIF válida.");
                String nombre = p.getSubmittedFileName();
                Integer idUsuario = entero(req.getParameter("idUsuario"));
                if (!puede(s, cn, idUsuario)) { resp.setStatus(403); json(resp, new JSONObject().put("ok", false).put("error", "Sin permiso")); return; }
                if (idUsuario == null) {
                    s.setAttribute(SESION_TEMP, new Object[]{datos, nombre});
                    json(resp, new JSONObject().put("ok", true).put("msg", "Arte cargado.").put("bytes", datos.length));
                } else {
                    CumpleArte.guardarArte(cn, idUsuario, datos, nombre, yo);
                    LogActividad.registrar(req, "VACACIONES", "ACTUALIZAR", "Cargo arte de cumpleanos del usuario " + idUsuario);
                    json(resp, new JSONObject().put("ok", true).put("msg", "Arte guardado.").put("bytes", datos.length));
                }
                return;
            }
            String accion = req.getParameter("accion");
            Integer idUsuario = entero(req.getParameter("idUsuario"));
            if ("quitarTemp".equals(accion)) { s.removeAttribute(SESION_TEMP); json(resp, new JSONObject().put("ok", true)); return; }
            if (idUsuario == null || !puede(s, cn, idUsuario)) { resp.setStatus(403); json(resp, new JSONObject().put("ok", false).put("error", "Sin permiso")); return; }
            if ("cumple".equals(accion)) {
                CumpleArte.guardarCumple(cn, idUsuario, entero(req.getParameter("mes")), entero(req.getParameter("dia")));
                LogActividad.registrar(req, "VACACIONES", "ACTUALIZAR", "Actualizo cumpleanos del usuario " + idUsuario);
                json(resp, new JSONObject().put("ok", true).put("msg", "Cumpleaños guardado."));
            } else if ("quitar".equals(accion)) {
                CumpleArte.quitarArte(cn, idUsuario);
                json(resp, new JSONObject().put("ok", true).put("msg", "Arte quitado."));
            } else if ("prueba".equals(accion)) {
                String destino = s.getAttribute("email") == null ? null : String.valueOf(s.getAttribute("email")).trim();
                CumpleEnvio.enviarPrueba(cn, idUsuario, destino);
                json(resp, new JSONObject().put("ok", true).put("msg", "Correo de prueba enviado a " + destino + "."));
            } else {
                json(resp, new JSONObject().put("ok", false).put("error", "Acción no válida"));
            }
        } catch (IllegalArgumentException e) {
            json(resp, new JSONObject().put("ok", false).put("error", e.getMessage()));
        } catch (Exception e) {
            e.printStackTrace();
            json(resp, new JSONObject().put("ok", false).put("error", "No se pudo completar la operación. ¿Se ejecutó el script 057? (" + e.getMessage() + ")"));
        }
    }

    private static byte[] leer(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[16384]; int n;
        while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
        return out.toByteArray();
    }
}
