package COMUN;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Evita que el navegador guarde en cache las paginas del modulo Control (y la de cerrar sesion): al cerrar sesion
 * y pulsar "atras" ya no se ve la pagina anterior con datos, el navegador vuelve a pedirla y el servidor lo manda al login.
 */
@WebFilter(filterName = "NoCacheFilter", urlPatterns = {"/Control/*", "/cerrar.jsp"})
public class NoCacheFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain) throws IOException, ServletException {
        if (resp instanceof HttpServletResponse) {
            HttpServletResponse r = (HttpServletResponse) resp;
            r.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
            r.setHeader("Pragma", "no-cache");
            r.setDateHeader("Expires", 0);
        }
        chain.doFilter(req, resp);
    }
}
