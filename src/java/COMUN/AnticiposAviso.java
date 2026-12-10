package COMUN;

import Servlets.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Aviso por correo de que el modulo de anticipos esta habilitado, al registrar la fecha de corte del mes.
 * Destinatarios: usuarios activos con correo y con acceso al modulo (permiso resuelto por cargo, departamento y
 * usuario, igual que al iniciar sesion). Fecha de apertura = dia en que se registra el corte; cierre = fecha de corte.
 * Se envia en un hilo aparte: si el correo falla o tarda, el registro de la fecha de corte no se ve afectado.
 */
public class AnticiposAviso {

    public static final String MODULO_AUDITORIA = "AUD";
    public static final String MODULO_CONTROL = "CTRL";

    private static final String[] MESES = {"enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
        "agosto", "septiembre", "octubre", "noviembre", "diciembre"};

    /** Nombre de quien registra la fecha de corte, para la firma del correo de aviso. */
    public static String firmante(jakarta.servlet.http.HttpSession s) {
        String n = s.getAttribute("nombre") == null ? "" : s.getAttribute("nombre").toString().trim();
        String a = s.getAttribute("apellidos") == null ? "" : s.getAttribute("apellidos").toString().trim();
        return (n + " " + a).trim();
    }

    /** Lanza el envio en segundo plano. No lanza excepciones. */
    public static void enviarAsync(final String modulo, final LocalDate corte, final String firmante, final String rutaFirma) {
        Thread t = new Thread(() -> {
            try {
                int n = enviar(modulo, corte, firmante, rutaFirma);
                System.out.println("AnticiposAviso[" + modulo + "]: aviso de apertura enviado a " + n + " usuarios.");
            } catch (Exception e) {
                System.out.println("AnticiposAviso[" + modulo + "]: no se pudo enviar el aviso. " + e);
            }
        }, "anticipos-aviso-" + modulo);
        t.setDaemon(true);
        t.start();
    }

    public static int enviar(String modulo, LocalDate corte, String firmante, String rutaFirma) throws Exception {
        return enviar(modulo, corte, LocalDate.now(), firmante, rutaFirma);
    }

    /** Igual, indicando la fecha de apertura que dira el correo (para reenviar un aviso que no salio en su momento). */
    public static int enviar(String modulo, LocalDate corte, LocalDate apertura, String firmante, String rutaFirma) throws Exception {
        if (!Servlets.MailConfig.SMTP_HABILITADO) return 0;
        rutaFirma = firmaDe(modulo, rutaFirma);
        String permiso = MODULO_AUDITORIA.equals(modulo) ? "ANTICIPOS_AUD_ACCESO" : "CONTROL_ACCESO";
        List<String> correos = MODULO_AUDITORIA.equals(modulo) ? destinatarios(permiso) : destinatariosControl();
        String prueba = Servlets.MailConfig.ANTICIPOS_AVISO_PRUEBA;
        if (prueba != null && !prueba.isEmpty()) {   // modo prueba: solo a esa direccion
            System.out.println("AnticiposAviso[" + modulo + "]: MODO PRUEBA, el aviso iria a " + correos.size() + " usuarios; se envia solo a " + prueba);
            correos = java.util.Collections.singletonList(prueba);
            return enviarA(correos, corte, apertura, firmante, rutaFirma, "[PRUEBA] ");
        }
        if (correos.isEmpty()) return 0;

        return enviarA(correos, corte, apertura, firmante, rutaFirma, "");
    }

    /**
     * Imagen de firma segun el modulo: Auditoria usa la de Arthurs (firma_correo_auditoria.png/.gif/.jpg, junto a la de
     * Latinconsulting). Si ese archivo no existe, se usa la de Latinconsulting para no enviar el correo sin firma.
     */
    public static String firmaDe(String modulo, String rutaFirma) {
        if (rutaFirma == null || !MODULO_AUDITORIA.equals(modulo)) return rutaFirma;
        java.io.File dir = new java.io.File(rutaFirma).getParentFile();
        for (String ext : new String[]{"png", "gif", "jpg", "jpeg"}) {   // acepta la firma como PNG, GIF o JPG
            java.io.File f = new java.io.File(dir, "firma_correo_auditoria." + ext);
            if (f.isFile()) return f.getPath();
        }
        return rutaFirma;
    }

    /** Envia el aviso a una lista concreta de correos (lo usa tambien la pagina de prueba). Lanza la excepcion real si falla. */
    public static int enviarA(List<String> correos, LocalDate corte, String firmante, String rutaFirma) throws Exception {
        return enviarA(correos, corte, firmante, rutaFirma, "");
    }

    public static int enviarA(List<String> correos, LocalDate corte, String firmante, String rutaFirma, String prefijoAsunto) throws Exception {
        return enviarA(correos, corte, LocalDate.now(), firmante, rutaFirma, prefijoAsunto);
    }

    public static int enviarA(List<String> correos, LocalDate corte, LocalDate apertura, String firmante, String rutaFirma, String prefijoAsunto) throws Exception {
        byte[] firma = null;   // imagen de firma (Latinconsulting); si no se encuentra, el correo sale sin ella
        try { if (rutaFirma != null) firma = java.nio.file.Files.readAllBytes(java.nio.file.Paths.get(rutaFirma)); } catch (Exception e) { firma = null; }
        String html = construirHtml(corte, apertura, firmante, firma != null);
        String asunto = prefijoAsunto + "Anticipos de sueldo de " + MESES[corte.getMonthValue() - 1] + " habilitados en PROMANET";
        return Servlets.Correo.enviarHtmlBcc(correos, asunto, html, firma, "firma");
    }

    public static List<String> destinatarios(String permiso) throws Exception { return destinatarios(permiso, null); }

    /** Cuentas genericas (no son una persona): nunca reciben el aviso. */
    private static final String[] GENERICOS = {"info", "recepcion", "presidencia", "soporte", "noreply", "no-reply",
        "contacto", "admin", "administracion", "gerencia", "ventas", "contabilidad", "secretaria"};

    private static boolean esGenerico(String correo) {
        String local = correo.substring(0, correo.indexOf('@')).toLowerCase();
        for (String g : GENERICOS) if (local.equals(g)) return true;
        return false;
    }

    /**
     * Audiencia exacta del aviso de Control: usuario activo, con acceso a Control (CONTROL_ACCESO), sin acceso a
     * Auditoria, con sueldo registrado (sin sueldo no puede solicitar anticipo) y con un correo personal valido.
     * Un solo correo por persona (el primero valido que no sea generico). Cada fila: {usuario, correo o "", motivo
     * de exclusion o "" si recibe el aviso}.
     */
    public static List<String[]> detalleControl() throws Exception {
        List<String[]> out = new ArrayList<>();
        Set<String> vistos = new LinkedHashSet<>();
        try (Connection cn = Conexion.getConnection()) {
            if (cn == null) return out;
            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT u.IDUSUARIO, u.IDROL, u.EMAIL, d.DEPARTAMENTO, u.NOMBRE, u.APELLIDOS, NVL(u.SUELDO,0) FROM USUARIO u " +
                    "LEFT JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = u.ID_ADM_DEPARTAMENTO " +
                    "WHERE u.ESTADO = 'a' ORDER BY u.NOMBRE, u.APELLIDOS");
                 ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Set<String> perm = PermisoHelper.cargarPermisos(rs.getInt(1), rs.getInt(2), rs.getString(4));
                    if (!perm.contains("CONTROL_ACCESO")) continue;   // no usa el modulo: ni se lista
                    String nombre = ((rs.getString(5) == null ? "" : rs.getString(5)) + " " + (rs.getString(6) == null ? "" : rs.getString(6))).trim();
                    if (perm.contains("ANTICIPOS_AUD_ACCESO")) { out.add(new String[]{nombre, "", "usa Auditor\u00eda"}); continue; }
                    if (rs.getDouble(7) <= 0) { out.add(new String[]{nombre, "", "sin sueldo registrado"}); continue; }
                    String elegido = null, e = rs.getString(3);
                    if (e != null) for (String c : e.split("[,;\\s]+")) {
                        c = c.trim();
                        if (c.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+") && !esGenerico(c)) { elegido = c; break; }
                    }
                    if (elegido == null) { out.add(new String[]{nombre, "", "sin correo personal v\u00e1lido"}); continue; }
                    if (!vistos.add(elegido.toLowerCase())) { out.add(new String[]{nombre, elegido, "correo repetido"}); continue; }
                    out.add(new String[]{nombre, elegido, ""});
                }
            }
        }
        return out;
    }

    /** Correos que reciben el aviso de Control (ver detalleControl). */
    public static List<String> destinatariosControl() throws Exception {
        List<String> l = new ArrayList<>();
        for (String[] f : detalleControl()) if (f[2].isEmpty()) l.add(f[1]);
        return l;
    }

    /** Usuarios con "permiso" y, si se indica, SIN "excluirSiTiene" (quien usa el modulo de Auditoria no usa el de Control). */
    public static List<String> destinatarios(String permiso, String excluirSiTiene) throws Exception {
        Set<String> out = new LinkedHashSet<>();
        try (Connection cn = Conexion.getConnection()) {
            if (cn == null) return new ArrayList<>();
            try (PreparedStatement st = cn.prepareStatement(
                    "SELECT u.IDUSUARIO, u.IDROL, u.EMAIL, d.DEPARTAMENTO FROM USUARIO u " +
                    "LEFT JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = u.ID_ADM_DEPARTAMENTO " +
                    "WHERE u.ESTADO = 'a' AND u.EMAIL IS NOT NULL");
                 ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Set<String> perm = PermisoHelper.cargarPermisos(rs.getInt(1), rs.getInt(2), rs.getString(4));
                    if (!perm.contains(permiso)) continue;
                    if (excluirSiTiene != null && perm.contains(excluirSiTiene)) continue;
                    String e = rs.getString(3);
                    if (e == null) continue;
                    for (String c : e.split("[,;\\s]+")) {
                        c = c.trim();
                        if (c.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) out.add(c);
                    }
                }
            }
        }
        return new ArrayList<>(out);
    }

    private static String fecha(LocalDate f) {
        return f.getDayOfMonth() + " de " + MESES[f.getMonthValue() - 1] + "/" + f.getYear();
    }

    private static String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    static String construirHtml(LocalDate corte, LocalDate apertura, String firmante, boolean conFirma) {
        String mes = MESES[corte.getMonthValue() - 1];
        return "<div style=\"font-family:Arial,Helvetica,sans-serif;font-size:14px;color:#222;line-height:1.5\">"
            + "<p>Estimados</p>"
            + "<p>Por medio del presente correo, les informamos que la plataforma <b><u>PROMANET</u></b> se encuentra habilitada "
            + "para que puedan realizar sus solicitudes de anticipos de sueldo correspondiente al mes de " + mes + ".</p>"
            + "<p>El sistema estar&aacute; disponible para la recepci&oacute;n de sus requerimientos estrictamente en el siguiente per&iacute;odo:</p>"
            + "<ul><li><b>Fecha de apertura:</b> " + fecha(apertura) + "</li>"
            + "<li><b>Fecha de cierre:</b> " + fecha(corte) + "</li></ul>"
            + "<p><b><u>Aviso importante:</u></b> Es de suma importancia que registren su solicitud dentro del plazo mencionado. "
            + "Por motivos administrativos y de cierre, no se procesar&aacute; ninguna solicitud que ingrese fuera de este horario, "
            + "les sugerimos realizar su tr&aacute;mite con la debida anticipaci&oacute;n para evitar cualquier inconveniente de &uacute;ltimo minuto.</p>"
            + "<p>Agradecemos su comprensi&oacute;n y puntualidad.</p>"
            + "<p><b>Saludos cordiales,</b></p>"
            + "<p><b>" + esc(firmante) + "</b></p>"
            + (conFirma ? "<p><img src=\"cid:firma\" alt=\"Firma\" width=\"600\" style=\"max-width:100%;height:auto\"></p>" : "")
            + "</div>";
    }
}
