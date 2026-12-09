package COMUN;

import java.sql.Blob;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.YearMonth;
import java.util.HashSet;
import java.util.Set;

/**
 * Arte de cumpleanos (imagen/GIF por usuario) y fecha de cumpleanos (USUARIO_CUMPLE). Tablas: docs/permisos/051 y 057.
 */
public class CumpleArte {

    public static final int MAX_BYTES = 6 * 1024 * 1024;   // el arte viaja incrustado en un correo para todos: se limita su peso

    /** Tipo real segun los primeros bytes (no se confia en la extension ni en lo que diga el navegador): PNG, JPEG o GIF; null si no. */
    public static String detectarMime(byte[] b) {
        if (b == null || b.length < 12) return null;
        if ((b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') return "image/png";
        if ((b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) return "image/jpeg";
        if (b[0] == 'G' && b[1] == 'I' && b[2] == 'F' && b[3] == '8') return "image/gif";
        return null;
    }

    /** Guarda (o reemplaza) el arte de un usuario. */
    public static void guardarArte(Connection cn, int idUsuario, byte[] datos, String nombre, int idSube) throws Exception {
        String mime = detectarMime(datos);
        if (mime == null) throw new IllegalArgumentException("El archivo no es una imagen PNG, JPG o GIF válida.");
        if (datos.length > MAX_BYTES) throw new IllegalArgumentException("La imagen pesa más de 6 MB.");
        boolean ac = cn.getAutoCommit();
        cn.setAutoCommit(false);
        try {
            try (PreparedStatement st = cn.prepareStatement("DELETE FROM USUARIO_CUMPLE_ARTE WHERE ID_USUARIO = ?")) { st.setInt(1, idUsuario); st.executeUpdate(); }
            try (PreparedStatement st = cn.prepareStatement(
                    "INSERT INTO USUARIO_CUMPLE_ARTE (ID_USUARIO, ARTE, MIME, NOMBRE, BYTES, ID_SUBE) VALUES (?, EMPTY_BLOB(), ?, ?, ?, ?)")) {
                st.setInt(1, idUsuario); st.setString(2, mime);
                st.setString(3, nombre == null ? null : (nombre.length() > 200 ? nombre.substring(0, 200) : nombre));
                st.setInt(4, datos.length); st.setInt(5, idSube);
                st.executeUpdate();
            }
            // El BLOB se llena a traves de su localizador (funciona en todas las versiones del driver, sin limite de 4000 bytes)
            try (PreparedStatement st = cn.prepareStatement("SELECT ARTE FROM USUARIO_CUMPLE_ARTE WHERE ID_USUARIO = ? FOR UPDATE")) {
                st.setInt(1, idUsuario);
                try (ResultSet rs = st.executeQuery()) {
                    if (!rs.next()) throw new Exception("No se pudo guardar el arte.");
                    Blob b = rs.getBlob(1);
                    b.setBytes(1, datos);
                }
            }
            cn.commit();
        } catch (Exception e) { cn.rollback(); throw e; }
        finally { cn.setAutoCommit(ac); }
    }

    /** {byte[] datos, String mime} o null si el usuario no tiene arte. */
    public static Object[] cargarArte(Connection cn, int idUsuario) throws Exception {
        try (PreparedStatement st = cn.prepareStatement("SELECT ARTE, MIME FROM USUARIO_CUMPLE_ARTE WHERE ID_USUARIO = ?")) {
            st.setInt(1, idUsuario);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return null;
                Blob b = rs.getBlob(1);
                return new Object[]{b.getBytes(1, (int) b.length()), rs.getString(2)};
            }
        }
    }

    public static void quitarArte(Connection cn, int idUsuario) throws Exception {
        try (PreparedStatement st = cn.prepareStatement("DELETE FROM USUARIO_CUMPLE_ARTE WHERE ID_USUARIO = ?")) { st.setInt(1, idUsuario); st.executeUpdate(); }
    }

    public static Set<Integer> idsConArte(Connection cn) throws Exception {
        Set<Integer> r = new HashSet<>();
        try (PreparedStatement st = cn.prepareStatement("SELECT ID_USUARIO FROM USUARIO_CUMPLE_ARTE"); ResultSet rs = st.executeQuery()) { while (rs.next()) r.add(rs.getInt(1)); }
        return r;
    }

    /** {mes, dia} del cumpleanos o null. */
    public static int[] cumpleDe(Connection cn, int idUsuario) throws Exception {
        try (PreparedStatement st = cn.prepareStatement("SELECT MES, DIA FROM USUARIO_CUMPLE WHERE ID_USUARIO = ?")) {
            st.setInt(1, idUsuario);
            try (ResultSet rs = st.executeQuery()) { return rs.next() ? new int[]{rs.getInt(1), rs.getInt(2)} : null; }
        }
    }

    /** Guarda el cumpleanos (dia y mes, sin anio). mes/dia null o 0 = quitarlo. */
    public static void guardarCumple(Connection cn, int idUsuario, Integer mes, Integer dia) throws Exception {
        if (mes == null || dia == null || mes == 0 || dia == 0) {
            try (PreparedStatement st = cn.prepareStatement("DELETE FROM USUARIO_CUMPLE WHERE ID_USUARIO = ?")) { st.setInt(1, idUsuario); st.executeUpdate(); }
            return;
        }
        if (mes < 1 || mes > 12 || dia < 1 || dia > YearMonth.of(2024, mes).lengthOfMonth()) throw new IllegalArgumentException("El día y el mes del cumpleaños no son válidos.");
        try (PreparedStatement st = cn.prepareStatement(
                "MERGE INTO USUARIO_CUMPLE c USING (SELECT ? AS ID FROM DUAL) s ON (c.ID_USUARIO = s.ID) " +
                "WHEN MATCHED THEN UPDATE SET c.MES = ?, c.DIA = ? WHEN NOT MATCHED THEN INSERT (ID_USUARIO, MES, DIA) VALUES (?, ?, ?)")) {
            st.setInt(1, idUsuario); st.setInt(2, mes); st.setInt(3, dia); st.setInt(4, idUsuario); st.setInt(5, mes); st.setInt(6, dia);
            st.executeUpdate();
        }
    }
}
