package Servlets;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

// Configuracion SMTP para el envio de correos (ej. bienvenida al crear un
// usuario). Sigue la misma convencion que Conexion.java: valores por
// defecto no sensibles en el codigo, y la clave real SIEMPRE viene de un
// archivo externo que NO esta en el repositorio -- nunca se hardcodea ni
// se sube a git.
public class MailConfig {

    public static String SMTP_HOST = "mail.buadnet.com.ec";
    public static int SMTP_PORT = 465;
    public static String SMTP_USER = "soporte@buadnet.com.ec";
    public static String SMTP_PASS = "";
    public static String SMTP_FROM_NOMBRE = "ProMaNet - Soporte";

    // IMAP: solo se usa para dejar una copia del correo en "Enviados"
    // despues de mandarlo por SMTP (SMTP puro no toca esa carpeta -- eso
    // lo hacen los clientes de correo, no el protocolo). Mismo host y
    // credenciales que el SMTP en la mayoria de hostings cPanel.
    public static String IMAP_HOST = "mail.buadnet.com.ec";
    public static int IMAP_PORT = 993;
    // El nombre de la carpeta "Enviados" varia segun el servidor -- se
    // intentan estas en orden hasta que una exista.
    public static String[] IMAP_CARPETAS_ENVIADOS = {"INBOX.Sent", "Sent", "Sent Items"};

    // Modo prueba del aviso de apertura de anticipos: si el archivo externo trae "anticipos.aviso.prueba=correo@dominio",
    // el aviso se envia SOLO a esa direccion (con "[PRUEBA]" en el asunto) en vez de a todos los usuarios del modulo.
    // Vacio = envio normal. Quitar la linea (y reiniciar Tomcat) para volver al envio real.
    public static String ANTICIPOS_AVISO_PRUEBA = "";

    // Igual para los avisos del horario de clases ("horarios.aviso.prueba=correo@dominio"): todos los correos de ese modulo
    // van solo a esa direccion, con "[PRUEBA]" en el asunto y la lista de los destinatarios reales en el texto.
    public static String HORARIOS_AVISO_PRUEBA = "";

    // Recordatorio por correo de la agenda legal (dia habil anterior a cada evento). Apagado por defecto: se enciende con
    // "legal.recordatorio=S" (y opcionalmente "legal.recordatorio.hora=16") en el db.properties del SERVIDOR DE PRODUCCION.
    // "legal.aviso.prueba=correo" manda todos esos correos solo a esa direccion (sin marcarlos como enviados).
    public static boolean LEGAL_RECORDATORIO = false;
    public static int LEGAL_RECORDATORIO_HORA = 16;
    public static String LEGAL_AVISO_PRUEBA = "";

    // Felicitacion de cumpleanos por correo (arte de cada usuario): "cumple.envio=S" la enciende (en produccion);
    // "cumple.envio.hora=6" la hora del dia (0-23); "cumple.aviso.prueba=correo" manda todo solo a esa direccion.
    public static boolean CUMPLE_ENVIO = false;
    public static int CUMPLE_HORA = 6;
    public static String CUMPLE_AVISO_PRUEBA = "";

    // true solo si se cargo una clave real desde el archivo externo.
    public static boolean SMTP_HABILITADO = false;

    static {
        try {
            // Mismo archivo/propiedad que usa Conexion.java para la base de
            // datos -- evita tener que mantener un segundo archivo en el
            // servidor. Claves nuevas: smtp.host, smtp.port, smtp.user,
            // smtp.pass, smtp.from.nombre (todas opcionales).
            String ruta = System.getProperty("promanet.db.config", "/opt/promanet/db.properties");
            File f = new File(ruta);
            if (f.exists()) {
                // Properties.load(InputStream) asume ISO-8859-1 por defecto
                // -- si la clave tiene tildes o "ñ" y el archivo se guardo en
                // UTF-8 (lo normal en Notepad/VSCode), se leeria mal. Se lee
                // explicitamente como UTF-8 con la sobrecarga que recibe un
                // Reader.
                Properties p = new Properties();
                FileInputStream in = new FileInputStream(f);
                try (InputStreamReader reader = new InputStreamReader(in, StandardCharsets.UTF_8)) {
                    p.load(reader);
                }
                SMTP_HOST = p.getProperty("smtp.host", SMTP_HOST);
                SMTP_PORT = Integer.parseInt(p.getProperty("smtp.port", String.valueOf(SMTP_PORT)).trim());
                SMTP_USER = p.getProperty("smtp.user", SMTP_USER);
                SMTP_PASS = p.getProperty("smtp.pass", SMTP_PASS);
                ANTICIPOS_AVISO_PRUEBA = p.getProperty("anticipos.aviso.prueba", "").trim();
                HORARIOS_AVISO_PRUEBA = p.getProperty("horarios.aviso.prueba", "").trim();
                LEGAL_RECORDATORIO = "S".equalsIgnoreCase(p.getProperty("legal.recordatorio", "N").trim());
                try { LEGAL_RECORDATORIO_HORA = Math.max(0, Math.min(23, Integer.parseInt(p.getProperty("legal.recordatorio.hora", "16").trim()))); } catch (Exception ignoreHora) { }
                LEGAL_AVISO_PRUEBA = p.getProperty("legal.aviso.prueba", "").trim();
                CUMPLE_ENVIO = "S".equalsIgnoreCase(p.getProperty("cumple.envio", "N").trim());
                try { CUMPLE_HORA = Math.max(0, Math.min(23, Integer.parseInt(p.getProperty("cumple.envio.hora", "6").trim()))); } catch (Exception ignoreHora2) { }
                CUMPLE_AVISO_PRUEBA = p.getProperty("cumple.aviso.prueba", "").trim();
                SMTP_FROM_NOMBRE = p.getProperty("smtp.from.nombre", SMTP_FROM_NOMBRE);
                IMAP_HOST = p.getProperty("imap.host", SMTP_HOST);
                IMAP_PORT = Integer.parseInt(p.getProperty("imap.port", String.valueOf(IMAP_PORT)).trim());
                System.out.println("MailConfig: configuracion cargada desde " + ruta
                        + " (smtp.pass " + (SMTP_PASS != null && !SMTP_PASS.trim().isEmpty() ? "presente" : "vacio o ausente") + ")");
            } else {
                System.out.println("MailConfig: no existe " + ruta + " -- correo de bienvenida deshabilitado "
                        + "(revisa que el nombre del archivo no tenga .txt agregado por error).");
            }
        } catch (Exception e) {
            System.out.println("MailConfig: no se pudo cargar config externa, correo queda deshabilitado. " + e);
        }
        SMTP_HABILITADO = SMTP_PASS != null && !SMTP_PASS.trim().isEmpty();
    }
}
