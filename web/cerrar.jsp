<%-- 
    Document   : cerrar
    Created on : mar 29, 2017, 4:04:50 p.m.
    Author     : Janvier
    Cierra la sesion y manda al login. La redireccion la hace el servidor (no depende de JavaScript) y la pagina no se guarda en cache.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    try { session.invalidate(); } catch (IllegalStateException ya) { /* la sesion ya estaba cerrada */ }
    response.sendRedirect(request.getContextPath() + "/index.jsp");
%>
