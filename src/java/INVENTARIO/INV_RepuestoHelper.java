package INVENTARIO;

import jakarta.servlet.http.HttpSession;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Arrays;
import java.util.List;

/** Utilidades compartidas del registro de repuestos y reparaciones de equipos (script 061). */
public class INV_RepuestoHelper {

    public static final List<String> TIPOS = Arrays.asList("MEMORIA", "DISCO", "BATERIA", "PANTALLA", "TECLADO", "BISAGRA", "MAINBOARD", "CARGADOR", "SERVICIO", "OTRO");

    public static boolean puedeVer(HttpSession s) {
        return COMUN.PermisoHelper.tiene(s, "INVENTARIO_REPUESTOS_VER") || COMUN.PermisoHelper.tiene(s, "INVENTARIO_REPUESTOS_GESTIONAR");
    }

    public static boolean puedeGestionar(HttpSession s) {
        return COMUN.PermisoHelper.tiene(s, "INVENTARIO_REPUESTOS_GESTIONAR");
    }

    public static String etiquetaTipo(String t) {
        if (t == null) return "";
        switch (t) {
            case "MEMORIA": return "Memoria RAM";
            case "DISCO": return "Disco";
            case "BATERIA": return "Batería";
            case "PANTALLA": return "Pantalla";
            case "TECLADO": return "Teclado";
            case "BISAGRA": return "Bisagra";
            case "MAINBOARD": return "Mainboard";
            case "CARGADOR": return "Cargador";
            case "SERVICIO": return "Servicio / mano de obra";
            default: return "Otro";
        }
    }

    /** {cantidad de renglones, total gastado, renglones sin costo} del equipo (solo activos). */
    public static double[] resumenEquipo(Connection cn, int idEquipo) throws Exception {
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT COUNT(*), NVL(SUM(CANTIDAD * COSTO_UNITARIO), 0), NVL(SUM(CASE WHEN COSTO_UNITARIO IS NULL THEN 1 ELSE 0 END), 0) " +
                "FROM INV_REPUESTO WHERE IDINVEQUIPO = ? AND ESTADO = 'A'")) {
            st.setInt(1, idEquipo);
            try (ResultSet rs = st.executeQuery()) {
                rs.next();
                return new double[]{rs.getInt(1), rs.getDouble(2), rs.getInt(3)};
            }
        }
    }

    /** Mismo resumen, solo para un ticket. */
    public static double[] resumenTicket(Connection cn, int idSoporte) throws Exception {
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT COUNT(*), NVL(SUM(CANTIDAD * COSTO_UNITARIO), 0), NVL(SUM(CASE WHEN COSTO_UNITARIO IS NULL THEN 1 ELSE 0 END), 0) " +
                "FROM INV_REPUESTO WHERE IDSOPORTE = ? AND ESTADO = 'A'")) {
            st.setInt(1, idSoporte);
            try (ResultSet rs = st.executeQuery()) {
                rs.next();
                return new double[]{rs.getInt(1), rs.getDouble(2), rs.getInt(3)};
            }
        }
    }

    public static String json(String s) {
        if (s == null) return "";
        StringBuilder b = new StringBuilder();
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"': b.append("\\\""); break;
                case '\\': b.append("\\\\"); break;
                case '\n': b.append("\\n"); break;
                case '\r': break;
                case '\t': b.append(' '); break;
                default: b.append(c);
            }
        }
        return b.toString();
    }
}
