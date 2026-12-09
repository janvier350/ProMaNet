package COMUN;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.time.LocalDateTime;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * Revisa cada 20 minutos si toca enviar la felicitacion de cumpleanos de hoy: a partir de la hora configurada (cumple.envio.hora,
 * por defecto 6). Solo corre si cumple.envio=S en el db.properties de ese servidor. Si hay mas de un servidor encendido,
 * CUMPLE_ENVIO evita duplicados.
 */
@WebListener
public class CumpleScheduler implements ServletContextListener {

    private ScheduledExecutorService ex;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try { CumpleEnvio.RUTA_FIRMA = sce.getServletContext().getRealPath("/assets/img/promanet/firma_correo.png"); } catch (Exception ignore) { }
        if (!Servlets.MailConfig.CUMPLE_ENVIO) {
            System.out.println("CumpleScheduler: felicitaciones de cumpleaños por correo APAGADAS (cumple.envio no es S).");
            return;
        }
        ex = Executors.newSingleThreadScheduledExecutor(r -> { Thread t = new Thread(r, "cumple-envio"); t.setDaemon(true); return t; });
        ex.scheduleWithFixedDelay(() -> {
            try {
                if (LocalDateTime.now().getHour() < Servlets.MailConfig.CUMPLE_HORA) return;
                CumpleEnvio.Resultado r = CumpleEnvio.ejecutar(true);
                if (r.enviados > 0 || !r.errores.isEmpty())
                    System.out.println("CumpleScheduler: " + r.enviados + " felicitación(es) enviada(s). Avisos: " + r.errores);
            } catch (Throwable t) { System.out.println("CumpleScheduler: " + t); }
        }, 1, 20, TimeUnit.MINUTES);
        System.out.println("CumpleScheduler: felicitaciones de cumpleaños ENCENDIDAS (desde las " + Servlets.MailConfig.CUMPLE_HORA + ":00 del dia del cumpleaños).");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) { if (ex != null) ex.shutdownNow(); }
}
