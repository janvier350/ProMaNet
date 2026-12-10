package COMUN;

import Servlets.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Felicitacion de cumpleanos por correo: el arte de cada usuario (imagen o GIF) mas la firma de Recepcion, enviado a TODOS los
 * usuarios activos con correo. Sale a la hora configurada (cumple.envio.hora, por defecto 6:00) del dia del cumpleanos; si cae
 * sabado se envia el viernes anterior y si cae domingo, el lunes siguiente. Cada felicitacion se envia una sola vez por anio
 * (CUMPLE_ENVIO). Sin arte cargado no se envia nada (se avisa en Vacaciones > Cumpleanos).
 * Con cumple.aviso.prueba el correo va solo a esa direccion y no se marca como enviado.
 */
public class CumpleEnvio {

    public static class Item {
        public int idUsuario, anio;
        public String nombre;
        public LocalDate cumple, envio;
        public boolean tieneArte, yaEnviado;
    }

    public static class Resultado {
        public LocalDate hoy = LocalDate.now();
        public List<String> detalle = new ArrayList<>(), errores = new ArrayList<>();
        public int enviados;
    }

    /** Dia en que se envia: el del cumpleanos, salvo sabado (viernes) y domingo (lunes). */
    public static LocalDate fechaEnvio(LocalDate cumple) {
        if (cumple.getDayOfWeek() == DayOfWeek.SATURDAY) return cumple.minusDays(1);
        if (cumple.getDayOfWeek() == DayOfWeek.SUNDAY) return cumple.plusDays(1);
        return cumple;
    }

    private static String titulo(String s) {
        if (s == null || s.trim().isEmpty()) return "";
        String t = s.trim().split("\\s+")[0];
        return t.substring(0, 1).toUpperCase() + t.substring(1).toLowerCase();
    }

    /** Felicitaciones cuyo dia de envio cae entre desde y desde+dias (ambos inclusive), con su estado de arte y envio. */
    public static List<Item> proximos(Connection cn, LocalDate desde, int dias) throws Exception {
        List<Item> r = new ArrayList<>();
        Set<Integer> conArte = CumpleArte.idsConArte(cn);
        LocalDate hasta = desde.plusDays(dias);
        String sql = "SELECT c.ID_USUARIO, c.MES, c.DIA, u.NOMBRE, u.APELLIDOS FROM USUARIO_CUMPLE c JOIN USUARIO u ON u.IDUSUARIO = c.ID_USUARIO WHERE u.ESTADO = 'a'";
        try (PreparedStatement st = cn.prepareStatement(sql); ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                int mes = rs.getInt(2), dia = rs.getInt(3);
                for (int y = desde.getYear() - 1; y <= hasta.getYear() + 1; y++) {
                    LocalDate bd;
                    try { bd = LocalDate.of(y, mes, Math.min(dia, YearMonth.of(y, mes).lengthOfMonth())); } catch (Exception e) { continue; }
                    LocalDate envio = fechaEnvio(bd);
                    if (envio.isBefore(desde) || envio.isAfter(hasta)) continue;
                    Item it = new Item();
                    it.idUsuario = rs.getInt(1); it.anio = y; it.cumple = bd; it.envio = envio;
                    it.nombre = (titulo(rs.getString(4)) + " " + titulo(rs.getString(5))).trim();
                    it.tieneArte = conArte.contains(it.idUsuario);
                    r.add(it);
                }
            }
        }
        // marcar los ya enviados
        try (PreparedStatement st = cn.prepareStatement("SELECT COUNT(*) FROM CUMPLE_ENVIO WHERE ID_USUARIO = ? AND ANIO = ?")) {
            for (Item it : r) {
                st.setInt(1, it.idUsuario); st.setInt(2, it.anio);
                try (ResultSet rs = st.executeQuery()) { it.yaEnviado = rs.next() && rs.getInt(1) > 0; }
            }
        }
        r.sort((a, b) -> a.envio.compareTo(b.envio));
        return r;
    }

    /** Anio de cumpleanos cuyo envio cae en "hoy" para ese usuario (activo, con fecha de cumpleanos), o null. Lo usa el pop-up de Mi dia. */
    public static Integer anioEnvioHoy(Connection cn, int idUsuario, LocalDate hoy) throws Exception {
        int[] c = CumpleArte.cumpleDe(cn, idUsuario);
        if (c == null || c[0] < 1) return null;
        try (PreparedStatement st = cn.prepareStatement("SELECT COUNT(*) FROM USUARIO WHERE IDUSUARIO = ? AND ESTADO = 'a'")) {
            st.setInt(1, idUsuario);
            try (ResultSet rs = st.executeQuery()) { if (!rs.next() || rs.getInt(1) == 0) return null; }
        }
        for (int y = hoy.getYear() - 1; y <= hoy.getYear() + 1; y++) {
            try {
                LocalDate bd = LocalDate.of(y, c[0], Math.min(c[1], YearMonth.of(y, c[0]).lengthOfMonth()));
                if (fechaEnvio(bd).equals(hoy)) return y;
            } catch (Exception e) { /* fecha invalida */ }
        }
        return null;
    }

    /** Correos validos de todos los usuarios activos. */
    public static List<String> destinatarios(Connection cn) throws Exception {
        Set<String> out = new LinkedHashSet<>();
        try (PreparedStatement st = cn.prepareStatement("SELECT EMAIL FROM USUARIO WHERE ESTADO = 'a' AND EMAIL IS NOT NULL"); ResultSet rs = st.executeQuery()) {
            while (rs.next()) for (String c : rs.getString(1).split("[,;\\s]+")) { c = c.trim(); if (c.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) out.add(c); }
        }
        return new ArrayList<>(out);
    }

    static String html(String nombre, String mimeArte) {
        String n = nombre.replace("&", "&amp;").replace("<", "&lt;").replace("\"", "&quot;");
        return "<div style=\"text-align:center;font-family:Arial,Helvetica,sans-serif\">"
             + "<img src=\"cid:arte\" alt=\"&iexcl;Feliz cumplea&ntilde;os, " + n + "!\" style=\"width:100%;max-width:600px;height:auto;border:0\"><br><br>"
             + "<img src=\"cid:firma\" alt=\"Recepci&oacute;n\" style=\"width:100%;max-width:600px;height:auto;border:0\">"
             + "</div>";
    }

    /** Envia el correo de un cumpleanero a la lista dada. Devuelve cuantos destinatarios. */
    private static int enviarA(Connection cn, Item it, List<String> destinos, String prefijoAsunto, String rutaFirma) throws Exception {
        Object[] arte = CumpleArte.cargarArte(cn, it.idUsuario);
        if (arte == null) throw new IllegalArgumentException("Falta cargar el arte de " + it.nombre + ".");
        List<Object[]> imgs = new ArrayList<>();
        imgs.add(new Object[]{"arte", arte[0], arte[1]});
        byte[] firma = null;
        try { if (rutaFirma != null) firma = java.nio.file.Files.readAllBytes(java.nio.file.Paths.get(rutaFirma)); } catch (Exception e) { firma = null; }
        if (firma != null) imgs.add(new Object[]{"firma", firma, "image/png"});
        String cuerpo = html(it.nombre, (String) arte[1]);
        if (firma == null) cuerpo = cuerpo.replace("<img src=\"cid:firma\" alt=\"Recepci&oacute;n\" style=\"width:100%;max-width:600px;height:auto;border:0\">", "");
        return Servlets.Correo.enviarHtmlBcc(destinos, prefijoAsunto + "¡Feliz cumpleaños, " + it.nombre + "!", cuerpo, imgs);
    }

    /** Ruta de la firma de Recepcion (la misma de los demas correos); la fija el listener/servlet con el contexto. */
    public static volatile String RUTA_FIRMA = null;

    /** enviar=false solo muestra lo que se enviaria hoy. */
    public static Resultado ejecutar(boolean enviar) throws Exception {
        Resultado r = new Resultado();
        String prueba = Servlets.MailConfig.CUMPLE_AVISO_PRUEBA;
        boolean modoPrueba = prueba != null && !prueba.isEmpty();
        try (Connection cn = Conexion.getConnection()) {
            if (cn == null) throw new Exception("Sin conexión a la base de datos");
            List<String> todos = null;
            for (Item it : proximos(cn, r.hoy, 0)) {
                if (!it.envio.equals(r.hoy)) continue;
                if (it.yaEnviado && !modoPrueba) continue;
                if (!it.tieneArte) { r.errores.add("No se envió la felicitación de " + it.nombre + ": no tiene arte cargado."); continue; }
                if (todos == null) todos = destinatarios(cn);
                r.detalle.add(it.nombre + " (cumple el " + it.cumple + ") → " + todos.size() + " destinatarios" + (modoPrueba ? " [MODO PRUEBA: solo " + prueba + "]" : ""));
                if (!enviar) continue;
                if (!Servlets.MailConfig.SMTP_HABILITADO) { r.errores.add("SMTP deshabilitado en este servidor: no se envió nada."); break; }
                try {
                    List<String> destinos = todos;
                    String pref = "";
                    if (modoPrueba) { destinos = new ArrayList<>(); destinos.add(prueba); pref = "[PRUEBA] "; }
                    int n = enviarA(cn, it, destinos, pref, RUTA_FIRMA);
                    if (n > 0) {
                        r.enviados++;
                        if (!modoPrueba) {
                            try (PreparedStatement ins = cn.prepareStatement("INSERT INTO CUMPLE_ENVIO (ID_USUARIO, ANIO, DESTINATARIOS) VALUES (?, ?, ?)")) {
                                ins.setInt(1, it.idUsuario); ins.setInt(2, it.anio); ins.setInt(3, n); ins.executeUpdate();
                            }
                        }
                    }
                } catch (Exception ex) { r.errores.add("Falló la felicitación de " + it.nombre + ": " + ex.getMessage()); }
            }
        }
        return r;
    }

    /** Prueba: manda el arte de un usuario SOLO a la direccion indicada (con [PRUEBA] en el asunto). */
    public static void enviarPrueba(Connection cn, int idUsuario, String destino) throws Exception {
        if (!Servlets.MailConfig.SMTP_HABILITADO) throw new IllegalArgumentException("El correo (SMTP) no está habilitado en este servidor.");
        if (destino == null || !destino.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) throw new IllegalArgumentException("Tu usuario no tiene un correo válido para recibir la prueba.");
        Item it = new Item();
        it.idUsuario = idUsuario;
        try (PreparedStatement st = cn.prepareStatement("SELECT NOMBRE, APELLIDOS FROM USUARIO WHERE IDUSUARIO = ?")) {
            st.setInt(1, idUsuario);
            try (ResultSet rs = st.executeQuery()) { if (!rs.next()) throw new IllegalArgumentException("Usuario no encontrado."); it.nombre = (titulo(rs.getString(1)) + " " + titulo(rs.getString(2))).trim(); }
        }
        List<String> d = new ArrayList<>(); d.add(destino);
        enviarA(cn, it, d, "[PRUEBA] ", RUTA_FIRMA);
    }
}
