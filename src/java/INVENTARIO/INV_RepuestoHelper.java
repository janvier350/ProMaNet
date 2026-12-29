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

    /**
     * A quien se carga el gasto de un repuesto: {idUsuario ("" si nadie), departamento, empresa}.
     * Quien tenia el equipo en la fecha del cambio (INV_ASIGNACION) y el departamento de esa persona hoy; si no hay asignacion
     * (equipo de respaldo o sin asignar), el departamento del equipo. Se guarda como "foto" en el repuesto, para que un cambio
     * posterior de departamento no mueva los gastos ya registrados.
     */
    public static String[] centroCosto(Connection cn, int idEquipo, java.time.LocalDate fecha) throws Exception {
        Integer usuario = null; String depto = null, empresa = null, deptoEquipo = null;
        try (PreparedStatement st = cn.prepareStatement(
                "SELECT IDUSUARIO FROM (SELECT a.IDUSUARIO FROM INV_ASIGNACION a WHERE a.IDINVEQUIPO = ? AND TRUNC(a.FECHAASIGNACION) <= ? " +
                "AND (a.FECHADEVOLUCION IS NULL OR TRUNC(a.FECHADEVOLUCION) >= ?) ORDER BY a.FECHAASIGNACION DESC) WHERE ROWNUM = 1")) {
            st.setInt(1, idEquipo); st.setDate(2, java.sql.Date.valueOf(fecha)); st.setDate(3, java.sql.Date.valueOf(fecha));
            try (ResultSet rs = st.executeQuery()) { if (rs.next()) usuario = rs.getInt(1); }
        }
        if (usuario != null) {
            try (PreparedStatement st = cn.prepareStatement("SELECT d.DEPARTAMENTO FROM USUARIO u JOIN ADM_DEPARTAMENTO d ON d.ID_DEPARTAMENTO = u.ID_ADM_DEPARTAMENTO WHERE u.IDUSUARIO = ?")) {
                st.setInt(1, usuario);
                try (ResultSet rs = st.executeQuery()) { if (rs.next()) depto = rs.getString(1); }
            }
        }
        try (PreparedStatement st = cn.prepareStatement("SELECT EMPRESA, DEPARTAMENTO FROM INV_EQUIPOS WHERE IDINVEQUIPO = ?")) {
            st.setInt(1, idEquipo);
            try (ResultSet rs = st.executeQuery()) { if (rs.next()) { empresa = rs.getString(1); deptoEquipo = rs.getString(2); } }
        }
        if (depto == null || depto.trim().isEmpty()) depto = (deptoEquipo == null || deptoEquipo.trim().isEmpty()) ? "SIN ASIGNAR" : deptoEquipo.trim();
        return new String[]{usuario == null ? "" : String.valueOf(usuario), depto, empresa == null ? "" : empresa.trim()};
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
