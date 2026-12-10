package Servlets;

import jakarta.mail.Authenticator;
import jakarta.mail.Flags;
import jakarta.mail.Folder;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Store;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import java.util.Date;
import java.util.Properties;

// Envio de correos por SMTP (cuenta soporte@buadnet.com.ec, hosting cPanel).
// Si no hay clave SMTP configurada en el servidor (ver MailConfig), enviar()
// no intenta nada y devuelve false -- quien llama debe tener un fallback
// (ej. el texto para copiar y pegar a mano que ya existia).
public class Correo {

    public static boolean enviar(String destinatario, String asunto, String cuerpoTexto) throws MessagingException {
        if (!MailConfig.SMTP_HABILITADO) return false;
        if (destinatario == null || destinatario.trim().isEmpty()) return false;

        Properties props = new Properties();
        props.put("mail.smtp.host", MailConfig.SMTP_HOST);
        props.put("mail.smtp.port", String.valueOf(MailConfig.SMTP_PORT));
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.ssl.enable", "true");
        // Muchos hostings cPanel usan un certificado que no encadena con la
        // confianza por defecto del JVM -- sin esto, el handshake SSL falla
        // con "unable to find valid certification path".
        props.put("mail.smtp.ssl.trust", MailConfig.SMTP_HOST);
        // Tiempos maximos: si el servidor de correo no responde, el envio falla en segundos en vez de quedarse colgado
        // (importante para los hilos en segundo plano, como el recordatorio de la agenda legal).
        props.put("mail.smtp.connectiontimeout", "15000");
        props.put("mail.smtp.timeout", "30000");
        props.put("mail.smtp.writetimeout", "30000");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(MailConfig.SMTP_USER, MailConfig.SMTP_PASS);
            }
        });

        MimeMessage msg = new MimeMessage(session);
        try {
            msg.setFrom(new InternetAddress(MailConfig.SMTP_USER, MailConfig.SMTP_FROM_NOMBRE));
        } catch (Exception e) {
            msg.setFrom(new InternetAddress(MailConfig.SMTP_USER));
        }
        msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(destinatario));
        msg.setSubject(asunto, "UTF-8");
        msg.setText(cuerpoTexto, "UTF-8");
        msg.setSentDate(new Date());

        Transport.send(msg);

        // Dejar una copia en "Enviados" para que quede evidencia -- SMTP
        // puro no toca esa carpeta (eso lo hacen los clientes de correo via
        // IMAP, no el protocolo de envio). Si esto falla no se considera
        // que el correo no se envio: ya salio por SMTP, esto es solo
        // cosmetico/evidencia.
        guardarCopiaEnviados(msg);

        return true;
    }

    /**
     * Un solo correo HTML con todos los destinatarios en copia oculta (BCC): cada persona ve solo su propio
     * mensaje, se hace una sola conexion y queda una sola copia en Enviados. Devuelve cuantos destinatarios
     * recibieron el envio. Si el SMTP no esta habilitado devuelve 0.
     */
    public static int enviarHtmlBcc(java.util.List<String> bcc, String asunto, String html) throws MessagingException {
        return enviarHtmlBcc(bcc, asunto, html, null, null);
    }

    /** Igual, con una imagen PNG incrustada que el HTML referencia como src="cid:&lt;cid&gt;" (ej. firma). */
    public static int enviarHtmlBcc(java.util.List<String> bcc, String asunto, String html, byte[] imagenPng, String cid) throws MessagingException {
        java.util.List<Object[]> imgs = new java.util.ArrayList<>();
        if (imagenPng != null && cid != null) {
            String m = COMUN.CumpleArte.detectarMime(imagenPng);   // PNG, JPG o GIF segun el contenido real, no la extension
            imgs.add(new Object[]{cid, imagenPng, m == null ? "image/png" : m});
        }
        return enviarHtmlBcc(bcc, asunto, html, imgs);
    }

    /** Igual, con varias imagenes incrustadas: cada una {cid, byte[], tipoMime}; el HTML las referencia como src="cid:cid". */
    public static int enviarHtmlBcc(java.util.List<String> bcc, String asunto, String html, java.util.List<Object[]> imagenes) throws MessagingException {
        if (!MailConfig.SMTP_HABILITADO || bcc == null || bcc.isEmpty()) return 0;
        Properties props = new Properties();
        props.put("mail.smtp.host", MailConfig.SMTP_HOST);
        props.put("mail.smtp.port", String.valueOf(MailConfig.SMTP_PORT));
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.ssl.enable", "true");
        props.put("mail.smtp.ssl.trust", MailConfig.SMTP_HOST);
        // Tiempos maximos: si el servidor de correo no responde, el envio falla en segundos en vez de quedarse colgado
        // (importante para los hilos en segundo plano, como el recordatorio de la agenda legal).
        props.put("mail.smtp.connectiontimeout", "15000");
        props.put("mail.smtp.timeout", "30000");
        props.put("mail.smtp.writetimeout", "30000");
        // Envio masivo: si el servidor rechaza alguna direccion (dominio mal escrito, buzon inexistente), el mensaje igual sale a
        // las demas en vez de fallar completo. Las rechazadas quedan en el log de Tomcat.
        props.put("mail.smtp.sendpartial", "true");
        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(MailConfig.SMTP_USER, MailConfig.SMTP_PASS);
            }
        });
        int enviados = 0;
        int lote = 40; // limite prudente de destinatarios por mensaje en hostings cPanel
        for (int i = 0; i < bcc.size(); i += lote) {
            java.util.List<String> parte = bcc.subList(i, Math.min(i + lote, bcc.size()));
            MimeMessage msg = new MimeMessage(session);
            try {
                msg.setFrom(new InternetAddress(MailConfig.SMTP_USER, MailConfig.SMTP_FROM_NOMBRE));
            } catch (Exception e) {
                msg.setFrom(new InternetAddress(MailConfig.SMTP_USER));
            }
            msg.setRecipient(Message.RecipientType.TO, new InternetAddress(MailConfig.SMTP_USER));
            msg.setRecipients(Message.RecipientType.BCC, InternetAddress.parse(String.join(",", parte)));
            msg.setSubject(asunto, "UTF-8");
            if (imagenes != null && !imagenes.isEmpty()) {
                jakarta.mail.internet.MimeMultipart mp = new jakarta.mail.internet.MimeMultipart("related");
                jakarta.mail.internet.MimeBodyPart cuerpo = new jakarta.mail.internet.MimeBodyPart();
                cuerpo.setContent(html, "text/html; charset=UTF-8");
                mp.addBodyPart(cuerpo);
                for (Object[] im : imagenes) {
                    jakarta.mail.internet.MimeBodyPart img = new jakarta.mail.internet.MimeBodyPart();
                    img.setDataHandler(new jakarta.activation.DataHandler(new jakarta.mail.util.ByteArrayDataSource((byte[]) im[1], (String) im[2])));
                    img.setHeader("Content-ID", "<" + im[0] + ">");
                    img.setDisposition(jakarta.mail.internet.MimeBodyPart.INLINE);
                    mp.addBodyPart(img);
                }
                msg.setContent(mp);
            } else {
                msg.setContent(html, "text/html; charset=UTF-8");
            }
            msg.setSentDate(new Date());
            int rechazadas = 0;
            try {
                Transport.send(msg);
            } catch (jakarta.mail.SendFailedException sfe) {
                jakarta.mail.Address[] validas = sfe.getValidSentAddresses(), invalidas = sfe.getInvalidAddresses();
                if (validas == null || validas.length == 0) throw sfe;   // no salio a nadie: es un fallo real
                rechazadas = invalidas == null ? 0 : invalidas.length;
                System.out.println("Correo: el mensaje '" + asunto + "' salio a " + validas.length + " destinatario(s) pero el servidor rechazo: "
                        + java.util.Arrays.toString(invalidas) + " (corrige esos correos en Usuarios)");
            }
            guardarCopiaEnviados(msg);
            enviados += parte.size() - rechazadas;
        }
        return enviados;
    }

    private static void guardarCopiaEnviados(MimeMessage msg) {
        try {
            msg.setFlag(Flags.Flag.SEEN, true);
        } catch (Exception ignore) {}

        Properties props = new Properties();
        props.put("mail.imap.ssl.enable", "true");
        props.put("mail.imap.ssl.trust", MailConfig.IMAP_HOST);
        props.put("mail.imap.connectiontimeout", "15000");
        props.put("mail.imap.timeout", "30000");
        Session imapSession = Session.getInstance(props);

        for (String nombreCarpeta : MailConfig.IMAP_CARPETAS_ENVIADOS) {
            Store store = null;
            Folder carpeta = null;
            try {
                store = imapSession.getStore("imaps");
                store.connect(MailConfig.IMAP_HOST, MailConfig.IMAP_PORT, MailConfig.SMTP_USER, MailConfig.SMTP_PASS);
                carpeta = store.getFolder(nombreCarpeta);
                if (!carpeta.exists()) continue;
                carpeta.open(Folder.READ_WRITE);
                carpeta.appendMessages(new Message[]{msg});
                return;
            } catch (Exception e) {
                System.out.println("Correo: no se pudo guardar copia en la carpeta '" + nombreCarpeta + "'. " + e);
            } finally {
                try { if (carpeta != null && carpeta.isOpen()) carpeta.close(false); } catch (Exception ignore) {}
                try { if (store != null) store.close(); } catch (Exception ignore) {}
            }
        }
        System.out.println("Correo: no se encontro ninguna carpeta de Enviados conocida ("
                + String.join(", ", MailConfig.IMAP_CARPETAS_ENVIADOS) + ") -- el correo SI se envio, solo no quedo copia.");
    }
}
