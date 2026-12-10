<%-- 
 Document   : PRO_Dashboard
 Created on : 1 oct 2023, 23:56:58
 Author     : Backup
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page contentType="text/html" 
        import=" java.util.Date"
        %>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.DriverManager"%>
<%@page import=" java.util.Date" %>
<%@page import="java.net.URLEncoder"%>
<%!
    // URL-encode defensivo para armar links a SOP_EditarSolicitudes:
    // el texto del soporte es libre y puede traer %, &, #, +, etc.
    // Sin encodear, "iva 15%" rompe la URL con InvalidParameterException.
    private static String urlEnc(String s) {
        if (s == null) return "";
        try { return URLEncoder.encode(s, "UTF-8"); } catch (Exception e) { return ""; }
    }
%>
<!DOCTYPE html>
<%
String compania = (String) session.getAttribute("compania");
    String cargo = (String) session.getAttribute("cargo");    
    String nombre = (String) session.getAttribute("nombre");
    String apellidos = (String) session.getAttribute("apellidos");
    String codigo = (String) session.getAttribute("cod");
    String usuario = (String) session.getAttribute("usuario");
    String user = (String) session.getAttribute("userDB");
    String pass = (String) session.getAttribute("passDB");
    String ip = (String) session.getAttribute("ipDB");
    //String url = new String("jdbc:oracle:thin:@"+ip);
    String url = new String(""+ip);
        String FlagFiltro = request.getParameter("filtro");

        String roltodo = (String) session.getAttribute("roltodo");

     String departamento = (String) session.getAttribute("departamento");
     //String idDepartamento =  request.getParameter("idDepartamento");
     
    if(session.getAttribute("usuario")==null){
             response.sendRedirect("../sesionExpirada.jsp");
             return;
             }else if (session.isNew()){
             response.sendRedirect("../sesionExpirada.jsp");
             return;
             }
             if(cargo.equals("ADMINISTRACION")||cargo.equals("ADMINISTRADOR")||cargo.equals("ASISTENTE")||cargo.equals("PASANTE")||cargo.equals("CONTRALOR")||cargo.equals("JEFE")||cargo.equals("ANALISTA")){
                }else{
                    response.sendRedirect("sesionInvalida.jsp");
                    return;
             }
             
 String EstTrab ="";
    if(FlagFiltro==null||FlagFiltro.equals(null)){
       EstTrab= "IS NOT NULL";
    }else if (FlagFiltro.equals("1")){
       EstTrab= "='T'";
    }else if (FlagFiltro.equals("2")){
       EstTrab= "='P'";
    }else if (FlagFiltro.equals("3")){
       EstTrab= "='A'";
    }else{
       EstTrab= "IS NOT NULL";
    }
%>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">

        <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
        <link rel="apple-touch-icon" sizes="76x76" href="../assets/img/apple-icon.png">
        <link rel="icon" type="image/png" href="../assets/img/favicon.png">
        <title>
            Proyectos
        </title>
        <!--     Fonts and icons     -->
        <link href="https://fonts.googleapis.com/css?family=Open+Sans:300,400,600,700" rel="stylesheet" />
        <!-- Nucleo Icons -->
        <link href="../assets/css/nucleo-icons.css" rel="stylesheet" />
        <link href="../assets/css/nucleo-svg.css" rel="stylesheet" />
        <!-- Font Awesome Icons -->
        <script src="https://kit.fontawesome.com/42d5adcbca.js" crossorigin="anonymous"></script>
        <link href="../assets/css/nucleo-svg.css" rel="stylesheet" />
        <!-- CSS Files -->
        <link id="pagestyle" href="../assets/css/argon-dashboard.css?v=2.0.4" rel="stylesheet" />
        <link rel="stylesheet" href="../assets/css/custom-sidenav-toggle.css">


        <!--link para el modal-->
        <!--<meta name="viewport" content="width=device-width, initial-scale=1">-->
        <link rel="stylesheet" href="https://www.w3schools.com/w3css/4/w3.css">
        <!--fin links modal-->

    </head>
    

    <body class="g-sidenav-show   bg-gray-100">
        <div class="min-height-300 bg-primary position-absolute w-100"></div>
        <aside class="sidenav bg-white navbar navbar-vertical navbar-expand-xs border-0 border-radius-xl my-3 fixed-start ms-4 " id="sidenav-main">
            <div class="sidenav-header">
                <i class="fas fa-times p-3 cursor-pointer text-secondary opacity-5 position-absolute end-0 top-0 d-none d-xl-none" aria-hidden="true" id="iconSidenav"></i>
                <a class="navbar-brand m-0" href=" #" target="_blank">
                    <img src="../assets/img/promanetlogo.png" class="navbar-brand-img h-100" alt="main_logo">
                    <span class="ms-1 font-weight-bold">ProMaNet </span>
                </a>
            </div>
            <hr class="horizontal dark mt-0">
            <div class="collapse navbar-collapse  w-auto " id="sidenav-collapse-main">
                <ul class="navbar-nav">
                    <li class="nav-item">
                        <a class="nav-link active" href="../Proyectos/PRO_Dashboard.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-tv-2 text-primary text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Dashboard</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link " href="#">
                            <!--<a class="nav-link " href="../Proyectos/PRO_Lista.jsp">-->
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-calendar-grid-58 text-warning text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Lista de proyectos</span>
                        </a>
                    </li>
                    
                    <% 
 if(COMUN.PermisoHelper.tiene(session, "TALENTO_HUMANO_SUMINISTROS_ACCESO")){%>
                    <li class="nav-item">
                        <a class="nav-link " href="../Control/ADM_Dashboard.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-user-run text-bg-light text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Talento Humano</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link " href="../Inventario/INV_Dashboard.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-user-run text-bg-light text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Inventario Suministros</span>
                        </a>
                    </li>
 <%
                }else{
                   
             }
             
                        %>
                    
                    <li class="nav-item">
                        <a class="nav-link " href="../TODO_Cab_Trabajo.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-bullet-list-67 text-bg-light text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">TO - DO</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link " href="../Proyectos/PRO_Contactos.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-single-02 text-success text-sm opacity-10"></i>
                                <!--ni ni-single-copy-04-->
                            </div> 
                            <span class="nav-link-text ms-1">Contactos</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link " href="../Agenda.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-calendar-grid-58 text-info text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Agenda</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link " href="../Proyectos/Recursos.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-archive-2 text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Recursos</span>
                        </a>
                    </li>
                    <% if (COMUN.PermisoHelper.tiene(session, "MOVILIZACION_SOLICITAR")) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Movilizacion/MOV_Calendario.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-bus-front-12 text-info text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Movilizacion</span>
                        </a>
                    </li>
                    <% } %>
                    <% boolean tieneAudAcceso = COMUN.PermisoHelper.tiene(session, "ANTICIPOS_AUD_ACCESO");
                       boolean tieneAudGestionar = COMUN.PermisoHelper.tiene(session, "ANTICIPOS_AUD_GESTIONAR");
                       if (tieneAudAcceso) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Auditoria/AUD_SolicitarAnticipo.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-money-coins text-info text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Anticipos Auditoria</span>
                        </a>
                    </li>
                    <% } %>
                    <% if (tieneAudGestionar) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Auditoria/AUD_Dashboard.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-bullet-list-67 text-warning text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Gestionar Anticipos Aud.</span>
                        </a>
                    </li>
                    <% } %>
                    <% if (true) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Manuales/MAN_Indice.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-books text-success text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Manuales</span>
                        </a>
                    </li>
                    <% } %>
                    <%
                        // Ser jefe directo de alguien es un dato (no un permiso): se
                        // calcula antes para decidir si el jefe ve un solo enlace
                        // combinado (Mis Vacaciones + Aprobaciones) o el empleado
                        // regular ve solo el de "Mis Vacaciones" directo.
                        boolean esJefeDirecto = false;
                        try (java.sql.Connection cnJefe = Servlets.Conexion.getConnection()) {
                            if (cnJefe != null) {
                                String miIdStr = (String) session.getAttribute("cod");
                                try (java.sql.PreparedStatement stJefe = cnJefe.prepareStatement(
                                        "SELECT COUNT(*) FROM VAC_CONFIG_USUARIO WHERE ID_JEFE_DIRECTO = ?")) {
                                    stJefe.setString(1, miIdStr);
                                    try (java.sql.ResultSet rsJefe = stJefe.executeQuery()) {
                                        if (rsJefe.next()) esJefeDirecto = rsJefe.getInt(1) > 0;
                                    }
                                }
                            }
                        } catch (Exception exJefe) { exJefe.printStackTrace(); }
                    %>
                    <% if (esJefeDirecto) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Vacaciones/VAC_MiPanel.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-umbrella-13 text-warning text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Vacaciones</span>
                        </a>
                    </li>
                    <% } else if (COMUN.PermisoHelper.tiene(session, "VACACIONES_SOLICITAR")) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Vacaciones/VAC_MiSaldo.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-umbrella-13 text-warning text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Mis Vacaciones</span>
                        </a>
                    </li>
                    <% } %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Horarios/HOR_MisClases.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-hat-3 text-primary text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Horario de clases</span>
                        </a>
                    </li>
                    <% if (COMUN.PermisoHelper.tiene(session, "VACACIONES_CONFIGURAR") || COMUN.PermisoHelper.tiene(session, "VACACIONES_GESTIONAR")) { %>
                    <li class="nav-item">
                        <a class="nav-link " href="../Vacaciones/VAC_Dashboard.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-bullet-list-67 text-warning text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Administrar Vacaciones</span>
                        </a>
                    </li>
                    <% } %>
<!--                    <li class="nav-item">
                        <a class="nav-link " href="../ReporteGastos/ReporteGastosIndivi.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-books text-danger text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Reporte de Gastos</span>
                        </a>
                    </li>-->

                    <li class="nav-item mt-3">
                        <h6 class="ps-4 ms-2 text-uppercase text-xs font-weight-bolder opacity-6">Panel de control</h6>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link " href="../Proyectos/Perfil.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-single-02 text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Perfil</span>
                        </a>
                        <!--control de acceso--> 
                        <%if(usuario.equals("uparrales")){%>
                        <%}else if((departamento.equals("ADMINISTRACIÓN")||departamento.equals("TECNOLOGÍA")) && COMUN.PermisoHelper.tiene(session, "SOPORTES_ACCESO")){%>
<!--                        <a class="nav-link " href="../Control/ADM_Atrasos_ALL.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-archive-2 text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Reportes de atrasos</span>
                        </a>-->
                        <!--             <a class="nav-link " href="../Inventario/INV_Equipos.jsp">-->
<!--                        <a class="nav-link " href="../Inventario/INV_Inventarios.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-laptop text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Inventario</span>
                        </a>-->
                        <a class="nav-link " href="../Soportes/SOP_Dashboard.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-collection text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Soportes Sistemas</span>
                        </a>
                        <%}%>
                        <% if (COMUN.PermisoHelper.tiene(session, "INVENTARIO_MANTENIMIENTO_VER") || COMUN.PermisoHelper.tiene(session, "INVENTARIO_MANTENIMIENTO_GESTIONAR")) { %>
                        <a class="nav-link " href="../Inventario/INV_Mantenimientos.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-settings text-success text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Mantenimientos</span>
                        </a>
                        <% } %>
                        <%-- "Crear ticket" visible para TODOS los usuarios logueados,
                             incluso los que no tienen SOPORTES_ACCESO (ellos solo
                             crean, no gestionan). Pensado para los que casi nunca
                             crean uno y no se acuerdan como. --%>
                        <a class="nav-link " href="../Soportes/SOP_NuevoTicket.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-fat-add text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Crear ticket</span>
                        </a>
                        <%-- "Mis tickets": estado e historial de los tickets del propio usuario --%>
                        <a class="nav-link " href="../Soportes/SOP_MisTickets.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-tag text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Mis tickets</span>
                        </a>
                        <% if (COMUN.PermisoHelper.tiene(session, "AUDIT_VER_ACTIVIDAD")) { %>
                        <a class="nav-link " href="../Control/ADM_ActividadUsuarios.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-chart-bar-32 text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Actividad usuarios</span>
                        </a>
                        <% } %>

<!--                        <a class="nav-link " href="../cerrar.jsp">
                            <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                <i class="ni ni-button-power text-dark text-sm opacity-10"></i>
                            </div>
                            <span class="nav-link-text ms-1">Cerrar sesión</span>
                        </a>-->
                    </li>
                    <!--        <li class="nav-item">
                              <a class="nav-link " href="../pages/sign-in.html">
                                <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                  <i class="ni ni-single-copy-04 text-warning text-sm opacity-10"></i>
                                </div>
                                <span class="nav-link-text ms-1">Sign In</span>
                              </a>
                            </li>
                            <li class="nav-item">
                              <a class="nav-link " href="../pages/sign-up.html">
                                <div class="icon icon-shape icon-sm border-radius-md text-center me-2 d-flex align-items-center justify-content-center">
                                  <i class="ni ni-collection text-info text-sm opacity-10"></i>
                                </div>
                                <span class="nav-link-text ms-1">Sign Up</span>
                              </a>
                            </li>-->
                </ul>
            </div>
            <div class="sidenav-footer mx-3 ">
                <div class="card card-plain shadow-none" id="sidenavCard">
                    <img class="w-50 mx-auto" src="../assets/img/illustrations/icon-documentation.svg" alt="sidebar_illustration">
                    <div class="card-body text-center p-3 w-100 pt-0">
                        <div class="docs-info">
                            <h6 class="mb-0">Necesitas ayuda?</h6>
                            <p class="text-xs font-weight-bold mb-0">Visita nuestro Tutorial</p>
                        </div>
                    </div>
                </div>
                <a href="https://www.youtube.com/watch?v=1bAjqT_-p_E" target="_blank" class="btn btn-danger btn-sm w-100 mb-3">Video Tutorial</a>
                <a href="../cerrar.jsp"  class="btn btn-dark btn-sm w-100 mb-3">Cerrar Sesión</a>

            </div>
        </aside>
        <main class="main-content position-relative border-radius-lg ">
            <!-- Navbar -->
            <nav class="navbar navbar-main navbar-expand-lg px-0 mx-4 shadow-none border-radius-xl " id="navbarBlur" data-scroll="false">
                <div class="container-fluid py-1 px-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb bg-transparent mb-0 pb-0 pt-1 px-0 me-sm-6 me-5">
                            <li class="breadcrumb-item text-sm"><a class="opacity-5 text-white" href="javascript:;">Proyectos</a></li>
                            <li class="breadcrumb-item text-sm text-white active" aria-current="page">Dashboard</li>
                        </ol>
                        <h6 class="font-weight-bolder text-white mb-0">Dashboard</h6>
                    </nav>
                    <div class="collapse navbar-collapse mt-sm-0 mt-2 me-md-0 me-sm-4" id="navbar">
                        <div class="ms-md-auto pe-md-3 d-flex align-items-center">
                            <div class="input-group">
                                <span class=" text-body text-white-50"><i class="fa fa-home" ></i> <%=compania%></span>
                            </div>
                        </div>
                        <ul class="navbar-nav  justify-content-end">
                            <li class="nav-item d-flex align-items-center">
                                <a href="../Proyectos/Perfil.jsp" class="nav-link text-white font-weight-bold px-0">
                                    <i class="fa fa-user me-sm-1"></i>
                                    <span class="d-sm-inline d-none"> 
                                        <b> <%=nombre%> <%=apellidos%> </b>  </span>
                                </a>
                            </li>
                            <li class="nav-item ps-3 d-flex align-items-center">
                                <a href="javascript:;" class="nav-link text-white p-0" id="iconNavbarSidenav">
                                    <div class="sidenav-toggler-inner">
                                        <i class="sidenav-toggler-line bg-white"></i>
                                        <i class="sidenav-toggler-line bg-white"></i>
                                        <i class="sidenav-toggler-line bg-white"></i>
                                    </div>
                                </a>
                            </li>
                            <li class="nav-item px-3 d-flex align-items-center">
                                <a href="javascript:;" class="nav-link text-white p-0">
                                    <i class="fa fa-cog fixed-plugin-button-nav cursor-pointer"></i>
                                </a>
                            </li>
                            <li class="nav-item dropdown pe-2 d-flex align-items-center">
                                <a href="javascript:;" class="nav-link text-white p-0" id="dropdownMenuButton" data-bs-toggle="dropdown" aria-expanded="false">
                                    <i class="fa fa-bell cursor-pointer"></i>
                                </a>
                                <ul class="dropdown-menu  dropdown-menu-end  px-2 py-3 me-sm-n4" aria-labelledby="dropdownMenuButton">
                                    <li class="mb-2">
                                        <a class="dropdown-item border-radius-md" href="javascript:;">
                                            <div class="d-flex py-1">
                                                <div class="my-auto">
                                                    <img src="../assets/img/team-2.jpg" class="avatar avatar-sm  me-3 ">
                                                </div>
                                                <div class="d-flex flex-column justify-content-center">
                                                    <h6 class="text-sm font-weight-normal mb-1">
                                                        <span class="font-weight-bold">New message</span> from Laur
                                                    </h6>
                                                    <p class="text-xs text-secondary mb-0">
                                                        <i class="fa fa-clock me-1"></i>
                                                        13 minutes ago
                                                    </p>
                                                </div>
                                            </div>
                                        </a>
                                    </li>
                                    <li class="mb-2">
                                        <a class="dropdown-item border-radius-md" href="javascript:;">
                                            <div class="d-flex py-1">
                                                <div class="my-auto">
                                                    <img src="../assets/img/small-logos/logo-spotify.svg" class="avatar avatar-sm bg-gradient-dark  me-3 ">
                                                </div>
                                                <div class="d-flex flex-column justify-content-center">
                                                    <h6 class="text-sm font-weight-normal mb-1">
                                                        <span class="font-weight-bold">New album</span> by Travis Scott
                                                    </h6>
                                                    <p class="text-xs text-secondary mb-0">
                                                        <i class="fa fa-clock me-1"></i>
                                                        1 day
                                                    </p>
                                                </div>
                                            </div>
                                        </a>
                                    </li>
                                    <li>
                                        <a class="dropdown-item border-radius-md" href="javascript:;">
                                            <div class="d-flex py-1">
                                                <div class="avatar avatar-sm bg-gradient-secondary  me-3  my-auto">
                                                    <svg width="12px" height="12px" viewBox="0 0 43 36" version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
                                                    <title>credit-card</title>
                                                    <g stroke="none" stroke-width="1" fill="none" fill-rule="evenodd">
                                                    <g transform="translate(-2169.000000, -745.000000)" fill="#FFFFFF" fill-rule="nonzero">
                                                    <g transform="translate(1716.000000, 291.000000)">
                                                    <g transform="translate(453.000000, 454.000000)">
                                                    <path class="color-background" d="M43,10.7482083 L43,3.58333333 C43,1.60354167 41.3964583,0 39.4166667,0 L3.58333333,0 C1.60354167,0 0,1.60354167 0,3.58333333 L0,10.7482083 L43,10.7482083 Z" opacity="0.593633743"></path>
                                                    <path class="color-background" d="M0,16.125 L0,32.25 C0,34.2297917 1.60354167,35.8333333 3.58333333,35.8333333 L39.4166667,35.8333333 C41.3964583,35.8333333 43,34.2297917 43,32.25 L43,16.125 L0,16.125 Z M19.7083333,26.875 L7.16666667,26.875 L7.16666667,23.2916667 L19.7083333,23.2916667 L19.7083333,26.875 Z M35.8333333,26.875 L28.6666667,26.875 L28.6666667,23.2916667 L35.8333333,23.2916667 L35.8333333,26.875 Z"></path>
                                                    </g>
                                                    </g>
                                                    </g>
                                                    </g>
                                                    </svg>
                                                </div>
                                                <div class="d-flex flex-column justify-content-center">
                                                    <h6 class="text-sm font-weight-normal mb-1">
                                                        Payment successfully completed
                                                    </h6>
                                                    <p class="text-xs text-secondary mb-0">
                                                        <i class="fa fa-clock me-1"></i>
                                                        2 days
                                                    </p>
                                                </div>
                                            </div>
                                        </a>
                                    </li>
                                </ul>
                            </li>
                            <li class="nav-item ps-3 d-flex align-items-center">
                                <a href="../cerrar.jsp" class="nav-link text-white font-weight-bold px-0">
                                    <i class="fa fa-power-off me-sm-1"></i>
                                    <span class="d-sm-inline d-none"> 
                                    </span>
                                </a>
                            </li>
                        </ul>
                    </div>
                </div>
            </nav>
            <!-- End Navbar -->

            <div class="w3-container">


                <!--<button onclick="document.getElementById('id01').style.display='block'" class="card-body p-3">Registrar</button>-->


                <div id="id01"class="w3-modal w3-animate-opacity">
                    <div class="w3-modal-content w3-card-4">
                        <header class="w3-container w3"> 
                            <span onclick="document.getElementById('id01').style.display = 'none'" 
                                  class="w3-button w3-large w3-display-topright">&times;</span>
                            <h2 class ="text-dark">Notificar Atraso</h2>
                        </header>
                        <div class="w3-container">
                            <form  action="../ADM_Insertar_Atraso.jsp"  method="POST" >
                                <div class="modal-body">
                                    <div class="container-fluid">


                                        <div class="row">
                                            <div class="col-lg-12 ">
                                                <div class="form-group">
                                                    <label class=" control-label" for="Cliente" >Motivo</label>
                                                    <!--<input type="text" name="Cliente" id="Cliente" class="form-control" required />-->
                                                    <div class="form-group">
                                                        <select class=" form-control" id="motivo" name ="motivo">

                                                            <%
                                                                try{
                                                                DriverManager.registerDriver(new oracle.jdbc.driver.OracleDriver());
                                                                Connection   cn = DriverManager.getConnection(url, user, pass);
                                                                String sql = "select * from reg_biom_motivo where estado = 'A' order by 1";
                                                                PreparedStatement st = cn.prepareStatement(sql);
                                                                ResultSet rs = st.executeQuery();       
                                                                while (rs.next()) {
                                                            %>                                                                    
                                                            <option value="<%=rs.getString(1)%>"><%=rs.getString(2)%></option>
                                                            <%
                                                                }     
                                                                rs.close();
                                                                st.close();
                                                                cn.close();
                                                            }catch(Exception e){
                                                                 e.printStackTrace();
                                                            }

                                                            %>       
                                                        </select>
                                                    </div>

                                                </div>


                                            </div>
                                        </div>                                             
                                        <!--            <div class="row">
                                                    <div class="col-lg-12">
                                                        <div class="form-group">
                                                            <label for="Observacion" class="form-control-label">Observación</label>
                                                            <textarea class="form-control" id="observacion" name="observacion" ></textarea>
                                                        </div>  
                                                    </div>
                                                    </div>-->
                                    </div>

                                </div> 
                                <footer class="">
                                    <div class="modal-footer">
                                        <!--                <button type="button" class="btn btn-danger" data-dismiss="modal">Cerrar</button>-->
                                        <button type="submit" name="guardar" id="guardar" class="btn btn-warning bg-gradient-warning "  onclick="verificarTiempo()" >Guardar</button>
                                        <!--<button type="submit" name="guardar" id="guardar" class="btn btn-warning bg-gradient-warning "  >Guardar</button>-->

                                    </div>
                                </footer>
                            </form>

                        </div>

                    </div>
                </div>
            </div>

            <div class="container-fluid py-4">
                <% String _msjTk = request.getParameter("msj"); if (_msjTk != null && !_msjTk.trim().isEmpty()) { %>
                <div class="alert alert-success alert-dismissible fade show text-white" role="alert">
                    <i class="fas fa-check-circle me-1"></i><%= _msjTk.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;") %> <a href="../Soportes/SOP_MisTickets.jsp" class="text-white text-decoration-underline ms-2">Ver mis tickets</a>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
                </div>
                <% } %>
                <%@ include file="/_aviso_mantenimiento.jspf" %>
                <div class="row">

                    <% if ((COMUN.PermisoHelper.tiene(session, "CONTACTOS_ACCESO")||COMUN.PermisoHelper.tiene(session, "TODO_ACCESO")||COMUN.PermisoHelper.tiene(session, "AGENDA_ACCESO")||COMUN.PermisoHelper.tiene(session, "ACCESO_GENERAL")||cargo.equals("ADMINISTRACION")||cargo.equals("ADMINISTRADOR")||cargo.equals("CONTRALOR")||cargo.equals("JEFE")||cargo.equals("ANALISTA"))) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Proyectos/PRO_AccionesAdministrativas.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Gestione</p>
                                                <h5 class="font-weight-bolder">
                                                    ACCIONES ADMINISTRATIVAS
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-success text-sm font-weight-bolder">Contactos, agenda,</span>
                                                    <b class="text-success "> tareas y ejecutivos.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-success shadow-danger text-center rounded-circle">
                                                <i class="ni ni-collection text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "ACCESO_GENERAL")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Soportes/SOP_NuevoTicket.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Tickets </p>

                                                <h5 class="font-weight-bolder">Solicitar soporte </h5>
                                                <p class="mb-0">
                                                    <span class="text-primary text-sm font-weight-bolder">Genere un ticket </span>
                                                    <b class="text-primary ">para soporte técnico.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-danger shadow-primary text-center rounded-circle">
                                                <i class="ni ni-user-run text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <%-- Tarjeta "Generar ticket para otro ejecutivo" -- misma funcionalidad
                         que el bloque "Generar soporte" de Perfil.jsp, pero accesible
                         como modal directo desde el dashboard para los que crean tickets
                         por otros (CEOs, gerentes). Solo visible con SOPORTES_ATENDER. --%>
                    <% if (COMUN.PermisoHelper.tiene(session, "SOPORTES_ATENDER")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card" data-bs-toggle="modal" data-bs-target="#modalGenerarTicketOtro" style="cursor:pointer;">
                            <div class="card-body p-3">
                                <div class="row">
                                    <div class="col-8">
                                        <div class="numbers">
                                            <p class="text-sm mb-0 text-uppercase font-weight-bold">Generar</p>
                                            <h5 class="font-weight-bolder">GENERAR TICKET</h5>
                                            <p class="mb-0">
                                                <span class="text-warning text-sm font-weight-bolder">Para </span>
                                                <b class="text-warning">ejecutivos que no crean sus tickets.</b>
                                            </p>
                                        </div>
                                    </div>
                                    <div class="col-4 text-end">
                                        <div class="icon icon-shape bg-gradient-warning shadow text-center rounded-circle">
                                            <i class="fas fa-user-plus text-lg opacity-10 text-white" style="line-height:3rem;" aria-hidden="true"></i>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <% } %>

                    <%-- Mis tickets: todos los usuarios consultan el estado de SUS tickets.
                         El panel de gestion (staff) esta en "Soportes Sistemas" del menu lateral. --%>
                    <% if (COMUN.PermisoHelper.tiene(session, "ACCESO_GENERAL")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Soportes/SOP_MisTickets.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Tickets</p>
                                                <h5 class="font-weight-bolder">MIS TICKETS</h5>
                                                <p class="mb-0">
                                                    <span class="text-success text-sm font-weight-bolder"><b>Consulte   </b></span>
                                                    <b class="text-success ">el estado de sus solicitudes</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-dark shadow-danger text-center rounded-circle">
                                                <i class="fas fa-ticket-alt text-lg opacity-10 text-white" style="line-height:3rem;" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "INVENTARIO_SOLICITAR")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Inventario/INV_Solicitar_Suministro_Detalle.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Solicitar</p>
                                                <h5 class="font-weight-bolder">
                                                    SUMINISTROS
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-danger text-sm font-weight-bolder">Marcadores,resaltadores</span>
                                                    <b class="text-danger">papelerìa</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-warning shadow-success text-center rounded-circle">
                                                <i class="ni ni-folder-17 text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

<!--                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Inventario/INV_Solicitar_Suministro_Detalle.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">
                                                    Solicitar
                                                </p>
                                                <h5 class="font-weight-bolder">
                                                                                                        SUMINISTROS
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-danger text-sm font-weight-bolder">
                                                                                                                Marcadores,resaltadores
                                                    </span>
                                                    <b class="text-danger">
                                                        papelerìa
                                                    </b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-warning shadow-success text-center rounded-circle">
                                                <i class="ni ni-folder-17 text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>-->
<div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
<%if(usuario.equals("uparrales")){%>
                        <%}else if(cargo.equals("ADMINISTRADOR")||COMUN.PermisoHelper.tiene(session, "SUPERADMIN_ACCESO_TOTAL")||cargo.equals("JEFE")){%>
                        

                            <a href="../Inventario/INV_Equipos.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Computadoras </p>

                                                <h5 class="font-weight-bolder">Inventario de computadoras </h5>
                                                <p class="mb-0">
                                                    <span class="text-primary text-sm font-weight-bolder">Registre activos  </span>
                                                    <b class="text-primary ">de computo.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-primary shadow-primary text-center rounded-circle">
                                                <i class="ni ni-laptop text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>

                        <% } else if (COMUN.PermisoHelper.tiene(session, "MOVILIZACION_SOLICITAR")) { %>

                            <a href="../Movilizacion/MOV_Calendario.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Solicitar</p>
                                                <h5 class="font-weight-bolder">
                                                    MOVILIZACION
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-info text-sm font-weight-bolder">Consulte el calendario y</span>
                                                    <b class="text-info">solicite movilizacion</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-info shadow-success text-center rounded-circle">
                                                <i class="ni ni-bus-front-12 text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>

                        <% }%>
                        </div>
                    </div>
                    <% // Quien ya tiene acceso a Anticipos Auditoria no debe ver esta
                       // tarjeta: ambas terminan en la misma pagina (ver el redirect
                       // en ADM_Solicitar_Anticipo.jsp) y mostrar las dos confunde.
                       if (COMUN.PermisoHelper.tiene(session, "CONTROL_ACCESO") && !tieneAudAcceso && !tieneAudGestionar) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Control/ADM_Solicitar_Anticipo.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Solicitar</p>
                                                <h5 class="font-weight-bolder">
                                                    ANTICIPO
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-primary text-sm font-weight-bolder">Genere solicitud </span>
                                                    <b class="text-primary">de anticipo de sueldo</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-primary shadow-success text-center rounded-circle">
                                                <i class="ni ni-money-coins text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "VACACIONES_SOLICITAR")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Vacaciones/<%=esJefeDirecto ? "VAC_MiPanel.jsp" : "VAC_MiSaldo.jsp"%>">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Solicitar</p>
                                                <h5 class="font-weight-bolder">
                                                    VACACIONES
                                                </h5>
                                                <p class="mb-0">
                                                    <% if (esJefeDirecto) { %>
                                                    <span class="text-warning text-sm font-weight-bolder">Consulte su saldo y</span>
                                                    <b class="text-warning"> apruebe a su equipo.</b>
                                                    <% } else { %>
                                                    <span class="text-warning text-sm font-weight-bolder">Consulte su saldo y</span>
                                                    <b class="text-warning"> solicite vacaciones.</b>
                                                    <% } %>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-warning shadow-warning text-center rounded-circle">
                                                <i class="fa fa-umbrella-beach text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "VACACIONES_CONFIGURAR") || COMUN.PermisoHelper.tiene(session, "VACACIONES_GESTIONAR")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Vacaciones/VAC_Dashboard.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Administrar</p>
                                                <h5 class="font-weight-bolder">
                                                    VACACIONES
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-dark text-sm font-weight-bolder">Configuracion y</span>
                                                    <b class="text-dark"> aprobaciones.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-dark shadow-success text-center rounded-circle">
                                                <i class="fa fa-umbrella-beach text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if ((departamento.equals("ADMINISTRACIÓN")||departamento.equals("TECNOLOGÍA")) && COMUN.PermisoHelper.tiene(session, "SOPORTES_ACCESO")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Soportes/SOP_Dashboard.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Panel</p>
                                                <h5 class="font-weight-bolder">
                                                    SISTEMAS
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-dark text-sm font-weight-bolder">Administre soportes,</span>
                                                    <b class="text-dark"> equipos y usuarios.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-dark shadow-success text-center rounded-circle">
                                                <i class="ni ni-atom text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "TALENTO_HUMANO_SUMINISTROS_ACCESO")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Control/ADM_Dashboard.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Gestionar</p>
                                                <h5 class="font-weight-bolder">
                                                    TALENTO HUMANO
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-dark text-sm font-weight-bolder">Sueldos y</span>
                                                    <b class="text-dark"> anticipos del personal.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-faded-dark shadow-success text-center rounded-circle">
                                                <i class="ni ni-badge text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>

                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Inventario/INV_Dashboard.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Ver</p>
                                                <h5 class="font-weight-bolder">
                                                    INVENTARIO SUMINISTROS
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-warning text-sm font-weight-bolder">Consulte existencias</span>
                                                    <b class="text-warning"> de suministros.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-warning shadow-success text-center rounded-circle">
                                                <i class="ni ni-box-2 text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "LEGAL_ACCESO")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Legal/LEG_Dashboard.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Panel</p>
                                                <h5 class="font-weight-bolder">
                                                    LEGAL
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-info text-sm font-weight-bolder">Investigaciones</span>
                                                    <b class="text-info"> previas y seguimiento.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-info shadow-info text-center rounded-circle">
                                                <i class="ni ni-paper-diploma text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (COMUN.PermisoHelper.tiene(session, "CAPACITACIONES_ACCESO")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Capacitaciones/CAP_Seminarios.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Registro de</p>
                                                <h5 class="font-weight-bolder">
                                                    CAPACITACIONES
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-primary text-sm font-weight-bolder">Registre</span>
                                                    <b class="text-primary"> seminarios y facturacion.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-primary shadow-primary text-center rounded-circle">
                                                <i class="ni ni-hat-3 text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (tieneAudAcceso) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Auditoria/AUD_SolicitarAnticipo.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Anticipos</p>
                                                <h5 class="font-weight-bolder">
                                                    AUDITORIA
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-info text-sm font-weight-bolder">Solicite</span>
                                                    <b class="text-info"> anticipo de sueldo.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-info shadow-info text-center rounded-circle">
                                                <i class="fa fa-hand-holding-usd text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% if (tieneAudGestionar) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Auditoria/AUD_Dashboard.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Gestionar</p>
                                                <h5 class="font-weight-bolder">
                                                    ANTICIPOS AUD.
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-warning text-sm font-weight-bolder">Pague y</span>
                                                    <b class="text-warning"> administre anticipos.</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-warning shadow-warning text-center rounded-circle">
                                                <i class="fa fa-tasks text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <% boolean muestraComputadoras = !usuario.equals("uparrales")
                            && (cargo.equals("ADMINISTRADOR") || COMUN.PermisoHelper.tiene(session, "SUPERADMIN_ACCESO_TOTAL") || cargo.equals("JEFE")); %>
                    <% if (muestraComputadoras && COMUN.PermisoHelper.tiene(session, "MOVILIZACION_SOLICITAR")) { %>
                    <div class="col-xl-2 col-sm-6 mb-4">
                        <div class="card">
                            <a href="../Movilizacion/MOV_Calendario.jsp">
                                <div class="card-body p-3">
                                    <div class="row">
                                        <div class="col-8">
                                            <div class="numbers">
                                                <p class="text-sm mb-0 text-uppercase font-weight-bold">Solicitar</p>
                                                <h5 class="font-weight-bolder">
                                                    MOVILIZACION
                                                </h5>
                                                <p class="mb-0">
                                                    <span class="text-info text-sm font-weight-bolder">Consulte el calendario y</span>
                                                    <b class="text-info">solicite movilizacion</b>
                                                </p>
                                            </div>
                                        </div>
                                        <div class="col-4 text-end">
                                            <div class="icon icon-shape bg-gradient-info shadow-success text-center rounded-circle">
                                                <i class="ni ni-bus-front-12 text-lg opacity-10" aria-hidden="true"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </div>
                    <% } %>

                    <!--                    <div class="col-xl-2 col-sm-6">
                                            <div class="card">

                                                <a href="../Agenda.jsp">
                                                    <div class="card-body p-3">
                                                        <div class="row">
                                                            <div class="col-8">
                                                                <div class="numbers">
                                                                    <p class="text-sm mb-0 text-uppercase font-weight-bold">REUNIONES</p>
                                                                    <h5 class="font-weight-bolder">
                                                                        AGENDA
                                                                    </h5>
                                                                    <p class="mb-0">
                                                                        <span class="text-danger text-sm font-weight-bolder">Consulte sus reuniones</span> 
                                                                        <b class="text-danger ">pendientes del día</b>
                                                                    </p>
                                                                </div>
                                                            </div>
                                                            <div class="col-4 text-end">
                                                                <div class="icon icon-shape bg-gradient-warning shadow-warning text-center rounded-circle">
                                                                    <i class="ni ni-calendar-grid-58 text-lg opacity-10" aria-hidden="true"></i>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </a>
                                            </div>
                                        </div>-->
                </div>

                <!--para posible uso de otra tabla--> 
                <!--        <div class="row mt-4">
                        <div class="col-lg-7 mb-lg-0 mb-4">
                          <div class="card z-index-2 h-100">
                            <div class="card-header pb-0 pt-3 bg-transparent">
                              <h6 class="text-capitalize">TODO </h6> <p><%=roltodo%></p>
                              <p class="text-sm mb-0">
                                <i class="fa fa-arrow-up text-success"></i>
                                <span class="font-weight-bold">4% more</span> in 2023
                              </p>
                            </div>
                              
                              inicio tabla asistente
                          
                            
                            tabla asistente
                          </div>
                        </div>
                        <div class="col-lg-5">
                          <div class="card card-carousel overflow-hidden h-100 p-0">
                            <div id="carouselExampleCaptions" class="carousel slide h-100" data-bs-ride="carousel">
                              <div class="carousel-inner border-radius-lg h-100">
                                <div class="carousel-item h-100 active" style="background-image: url('../assets/img/carousel-1.jpg');
                      background-size: cover;">
                                  <div class="carousel-caption d-none d-md-block bottom-0 text-start start-0 ms-5">
                                    <div class="icon icon-shape icon-sm bg-white text-center border-radius-md mb-3">
                                      <i class="ni ni-camera-compact text-dark opacity-10"></i>
                                    </div>
                                    <h5 class="text-white mb-1">Panel de control</h5>
                                    <p>Ahora puedes ver el avance de tus tareas junto con tus colegas, con la nueva vista de gráficos.</p>
                                  </div>
                                </div>
                                <div class="carousel-item h-100" style="background-image: url('../assets/img/carousel-2.jpg');
                      background-size: cover;">
                                  <div class="carousel-caption d-none d-md-block bottom-0 text-start start-0 ms-5">
                                    <div class="icon icon-shape icon-sm bg-white text-center border-radius-md mb-3">
                                      <i class="ni ni-bulb-61 text-dark opacity-10"></i>
                                    </div>
                                    <h5 class="text-white mb-1">Indicadores de avance</h5>
                                    <p>Gestionar tus tareas y medir tu rendimiento con los indicadores.</p>
                                  </div>
                                </div>
                                <div class="carousel-item h-100" style="background-image: url('../assets/img/carousel-3.jpg');
                      background-size: cover;">
                                  <div class="carousel-caption d-none d-md-block bottom-0 text-start start-0 ms-5">
                                    <div class="icon icon-shape icon-sm bg-white text-center border-radius-md mb-3">
                                      <i class="ni ni-trophy text-dark opacity-10"></i>
                                    </div>
                                    <h5 class="text-white mb-1">Si lo que necesitas es terminar tus tareas más rápido!</h5>
                                    <p>No dudes en visitar nuestro tutorial.</p>
                                  </div>
                                </div>
                              </div>
                              <button class="carousel-control-prev w-5 me-3" type="button" data-bs-target="#carouselExampleCaptions" data-bs-slide="prev">
                                <span class="carousel-control-prev-icon" aria-hidden="true"></span>
                                <span class="visually-hidden">Previous</span>
                              </button>
                              <button class="carousel-control-next w-5 me-3" type="button" data-bs-target="#carouselExampleCaptions" data-bs-slide="next">
                                <span class="carousel-control-next-icon" aria-hidden="true"></span>
                                <span class="visually-hidden">Next</span>
                              </button>
                            </div>
                          </div>
                        </div>
                      </div>-->

                <!-- ===== HOY PARA TI: bloques personalizados (carga diferida; PRO_MiDiaBloque.jsp) ===== -->
                <style>
                    #mdFila .md-bloque { position:relative; }
                    .md-grip { position:absolute; top:8px; right:16px; z-index:5; cursor:grab; opacity:.25; font-size:20px; line-height:1; color:#8392ab; user-select:none; padding:2px 4px; }
                    .md-bloque:hover .md-grip { opacity:1; }
                    .md-ghost { opacity:.35; }
                    .md-ghost > * { outline:2px dashed #5e72e4; outline-offset:-2px; border-radius:1rem; }
                </style>
                <div id="miDia" class="mt-2">
                    <%-- Todas las tarjetas viven en una sola fila para poder reordenarlas arrastrando (SortableJS). El orden se guarda por usuario. --%>
                    <div class="row" id="mdFila">
                        <div class="col-12 mb-4 md-bloque" data-bloque="pendientes" id="mdPendientes" style="display:none"></div>
                        <% String[] _mdBloques = {"novedades","movilizacion","tickets","vacaciones","misclases","anticipos","equipo","ticketsdia","ausentes","clasesequipo","agendalegal","aniversarios","cumpleanos","usados","accesos"};
                           for (String _mdb : _mdBloques) { %>
                        <div class="col-xl-4 col-md-6 mb-4 md-bloque" data-bloque="<%= _mdb %>" id="md_<%= _mdb %>" style="display:none"></div>
                        <% } %>
                        <div class="col-12 mb-4 md-bloque" data-bloque="calendario" id="mdCalendario" style="display:none"></div>
                    </div>
                    <div class="text-end mb-3"><a href="javascript:;" id="mdRestablecer" class="text-xs text-secondary">Restablecer el orden de las tarjetas</a></div>
                </div>
                <script src="../assets/js/plugins/Sortable.min.js"></script>
                <script>
                (function () {
                    // Asa para arrastrar (se vuelve a poner cada vez que el contenido de la tarjeta se reemplaza)
                    function ponerGrip(el) {
                        var g = document.createElement('span'); g.className = 'md-grip'; g.title = 'Arrastra para mover esta tarjeta'; g.innerHTML = '&#10303;';
                        el.appendChild(g);
                    }
                    function cargar(bloque, contenedor) {
                        var el = document.getElementById(contenedor);
                        if (!el) return;
                        fetch('PRO_MiDiaBloque.jsp?b=' + bloque, {credentials: 'same-origin'})
                            .then(function (r) { return r.status === 200 ? r.text() : ''; })
                            .then(function (h) {
                                if (h && h.trim()) { el.innerHTML = h; ponerGrip(el); el.style.display = ''; }
                            })
                            .catch(function () { });
                    }
                    // Felicitacion de cumpleanos con confeti: una sola vez (el servidor la marca como vista). ?probarConfeti=1 la fuerza para probar.
                    (function () {
                        var prueba = location.search.indexOf('probarConfeti') !== -1;
                        fetch('PRO_MiDiaBloque.jsp?b=confeti' + (prueba ? '&prueba=1' : ''), {credentials: 'same-origin'})
                            .then(function (r) { return r.status === 200 ? r.text() : ''; })
                            .then(function (h) {
                                if (!h || h.indexOf('confetiDatos') === -1) return;
                                var tmp = document.createElement('div'); tmp.innerHTML = h;
                                var d = tmp.querySelector('#confetiDatos'); if (!d) return;   // OJO: la respuesta del JSP trae saltos de linea antes del div; firstChild seria un texto
                                var nombre = d.getAttribute('data-nombre') || '', atras = parseInt(d.getAttribute('data-atras') || '0', 10), fecha = d.getAttribute('data-fecha') || '';
                                var ov = document.createElement('div');
                                ov.style.cssText = 'position:fixed;inset:0;z-index:1999;background:rgba(20,20,60,.55);display:flex;align-items:center;justify-content:center;padding:16px;';
                                ov.innerHTML = '<div style="background:#fff;border-radius:16px;max-width:420px;width:100%;padding:28px 24px;text-align:center;box-shadow:0 20px 60px rgba(0,0,0,.35)">' +
                                    '<div style="font-size:56px;line-height:1">&#127874;</div>' +
                                    '<h3 style="margin:12px 0 4px;font-weight:700;color:#344767">&iexcl;Feliz cumplea&ntilde;os' + (nombre ? ', ' + nombre.replace(/[<>&"]/g, '') : '') + '!</h3>' +
                                    '<p style="color:#67748e;margin:0 0 18px">' + (atras > 0 ? 'Tu cumplea&ntilde;os fue el ' + fecha + ' &mdash; &iexcl;igual queremos felicitarte! ' : '') + 'Todo el equipo te desea un d&iacute;a lleno de alegr&iacute;a.</p>' +
                                    '<button type="button" class="btn bg-gradient-success text-white mb-0" id="cerrarFelicitacion">Gracias &#127881;</button></div>';
                                document.body.appendChild(ov);
                                if (!prueba) fetch('PRO_MiDiaBloque.jsp?b=confeti&visto=1', {credentials: 'same-origin'}).catch(function () { });   // ya se mostro: marcarla como vista
                                var cerrar = function () { if (ov.parentNode) ov.parentNode.removeChild(ov); };
                                document.getElementById('cerrarFelicitacion').onclick = cerrar;
                                ov.addEventListener('click', function (e) { if (e.target === ov) cerrar(); });
                                if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
                                var sc = document.createElement('script');
                                sc.src = '../assets/js/plugins/confetti.browser.js';   // canvas-confetti 1.9.3 (ISC), copia local
                                sc.onload = function () {
                                    var fin = Date.now() + 5000, colores = ['#2dce89', '#fb6340', '#5e72e4', '#f5365c', '#11cdef', '#ffd600'];
                                    (function frame() {
                                        window.confetti({particleCount: 5, angle: 60, spread: 60, origin: {x: 0, y: 0.7}, colors: colores, zIndex: 2000});
                                        window.confetti({particleCount: 5, angle: 120, spread: 60, origin: {x: 1, y: 0.7}, colors: colores, zIndex: 2000});
                                        if (Date.now() < fin) requestAnimationFrame(frame);
                                    })();
                                    window.confetti({particleCount: 150, spread: 100, origin: {y: 0.55}, colors: colores, zIndex: 2000});
                                };
                                document.head.appendChild(sc);
                            })
                            .catch(function () { });
                    })();
                    // ---- Orden de las tarjetas (drag & drop): se guarda por usuario en la base (PRO_MiDiaOrden.jsp) y en el navegador ----
                    (function () {
                        var fila = document.getElementById('mdFila'), KEY = 'promanet_md_orden';
                        if (!fila) return;
                        function actual() { return Array.prototype.map.call(fila.children, function (c) { return c.getAttribute('data-bloque'); }).filter(Boolean).join(','); }
                        function aplicar(csv) {
                            if (!csv) return;
                            var vistos = {};
                            csv.split(',').forEach(function (b) { var el = fila.querySelector('[data-bloque="' + b + '"]'); if (el && !vistos[b]) { vistos[b] = 1; fila.appendChild(el); } });
                            Array.prototype.slice.call(fila.children).forEach(function (c) { if (!vistos[c.getAttribute('data-bloque')]) fila.appendChild(c); });   // tarjetas nuevas: al final
                        }
                        function guardar() {
                            var o = actual();
                            try { localStorage.setItem(KEY, o); } catch (e) { }
                            fetch('PRO_MiDiaOrden.jsp', {method: 'POST', credentials: 'same-origin', headers: {'Content-Type': 'application/x-www-form-urlencoded'}, body: 'orden=' + encodeURIComponent(o)}).catch(function () { });
                        }
                        try { aplicar(localStorage.getItem(KEY)); } catch (e) { }          // inmediato, sin parpadeo
                        fetch('PRO_MiDiaOrden.jsp', {credentials: 'same-origin'})            // el guardado en el servidor manda (sigue al usuario en otros equipos)
                            .then(function (r) { return r.status === 200 ? r.text() : ''; })
                            .then(function (csv) { csv = (csv || '').trim(); if (csv && csv !== actual()) { aplicar(csv); try { localStorage.setItem(KEY, csv); } catch (e) { } } })
                            .catch(function () { });
                        if (window.Sortable) {
                            Sortable.create(fila, {draggable: '.md-bloque', handle: '.md-grip', animation: 150, ghostClass: 'md-ghost', delay: 120, delayOnTouchOnly: true, onEnd: guardar});
                        }
                        var rb = document.getElementById('mdRestablecer');
                        if (rb) rb.addEventListener('click', function () {
                            try { localStorage.removeItem(KEY); } catch (e) { }
                            fetch('PRO_MiDiaOrden.jsp', {method: 'POST', credentials: 'same-origin', headers: {'Content-Type': 'application/x-www-form-urlencoded'}, body: 'orden='})
                                .catch(function () { }).then(function () { location.reload(); });
                        });
                    })();
                    // Novedades "en ventana emergente": se muestran una por una al abrir el dashboard; "Entendido" la marca como vista (una vez por persona).
                    (function () {
                        fetch('PRO_MiDiaBloque.jsp?b=novedadmodal', {credentials: 'same-origin'})
                            .then(function (r) { return r.status === 200 ? r.text() : ''; })
                            .then(function (h) {
                                if (!h || h.indexOf('nm-item') === -1) return;
                                var tmp = document.createElement('div'); tmp.innerHTML = h;
                                var items = Array.prototype.slice.call(tmp.querySelectorAll('.nm-item'));
                                function mostrar() {
                                    var it = items.shift(); if (!it) return;
                                    var ov = document.createElement('div');
                                    ov.style.cssText = 'position:fixed;inset:0;z-index:1998;background:rgba(20,20,60,.55);display:flex;align-items:center;justify-content:center;padding:16px;';
                                    var caja = document.createElement('div');
                                    caja.style.cssText = 'background:#fff;border-radius:16px;max-width:520px;width:100%;max-height:85vh;overflow:auto;padding:26px 24px;box-shadow:0 20px 60px rgba(0,0,0,.35)';
                                    var ic = document.createElement('div'); ic.style.cssText = 'font-size:38px;line-height:1;text-align:center'; ic.innerHTML = '&#128227;';
                                    var t = document.createElement('h4'); t.style.cssText = 'margin:10px 0 8px;font-weight:700;color:#344767;text-align:center'; t.textContent = it.getAttribute('data-titulo') || '';
                                    var p = document.createElement('p'); p.style.cssText = 'color:#67748e;white-space:pre-line;margin:0 0 18px'; p.textContent = it.getAttribute('data-texto') || '';
                                    var bt = document.createElement('button'); bt.type = 'button'; bt.className = 'btn bg-gradient-info text-white mb-0 d-block mx-auto'; bt.textContent = 'Entendido';
                                    caja.appendChild(ic); caja.appendChild(t); if (p.textContent) caja.appendChild(p); caja.appendChild(bt); ov.appendChild(caja); document.body.appendChild(ov);
                                    bt.onclick = function () {
                                        fetch('PRO_MiDiaBloque.jsp?b=novedadmodal&visto=' + encodeURIComponent(it.getAttribute('data-id')), {credentials: 'same-origin'}).catch(function () { });
                                        ov.parentNode.removeChild(ov); mostrar();
                                    };
                                }
                                mostrar();
                            })
                            .catch(function () { });
                    })();
                    // Arte de cumpleanos en ventana emergente: el dia del envio del correo, una vez por persona. ?probarArte=1 la muestra sin marcarla (solo Marketing/Sistemas).
                    (function () {
                        var prueba = location.search.indexOf('probarArte') !== -1;
                        fetch('PRO_MiDiaBloque.jsp?b=cumplearte' + (prueba ? '&prueba=1' : ''), {credentials: 'same-origin'})
                            .then(function (r) { return r.status === 200 ? r.text() : ''; })
                            .then(function (h) {
                                if (!h || h.indexOf('ca-item') === -1) return;
                                var tmp = document.createElement('div'); tmp.innerHTML = h;
                                var items = Array.prototype.slice.call(tmp.querySelectorAll('.ca-item'));
                                function mostrar() {
                                    var it = items.shift(); if (!it) return;
                                    var id = it.getAttribute('data-id'), nombre = (it.getAttribute('data-nombre') || '').replace(/[<>&"]/g, '');
                                    var ov = document.createElement('div');
                                    ov.style.cssText = 'position:fixed;inset:0;z-index:1997;background:rgba(20,20,60,.6);display:flex;align-items:center;justify-content:center;padding:16px;';
                                    var caja = document.createElement('div');
                                    caja.style.cssText = 'background:#fff;border-radius:16px;max-width:640px;width:100%;max-height:92vh;overflow:auto;padding:16px;text-align:center;box-shadow:0 20px 60px rgba(0,0,0,.35)';
                                    var img = document.createElement('img');
                                    img.src = '../ArteCumple?id=' + encodeURIComponent(id) + (prueba ? '' : '&hoy=1') + '&v=' + encodeURIComponent(it.getAttribute('data-v') || '');
                                    img.alt = '\u00a1Feliz cumplea\u00f1os, ' + nombre + '!';
                                    img.style.cssText = 'width:100%;height:auto;border-radius:10px;display:block;margin:0 auto 12px';
                                    var bt = document.createElement('button'); bt.type = 'button'; bt.className = 'btn bg-gradient-success text-white mb-0'; bt.textContent = 'Cerrar';
                                    caja.appendChild(img); caja.appendChild(bt); ov.appendChild(caja); document.body.appendChild(ov);
                                    img.onerror = function () { if (ov.parentNode) ov.parentNode.removeChild(ov); mostrar(); };   // sin permiso o sin arte: no dejar un cuadro vacio
                                    var cerrar = function () {
                                        if (!prueba) fetch('PRO_MiDiaBloque.jsp?b=cumplearte&visto=' + encodeURIComponent(id) + '&anio=' + encodeURIComponent(it.getAttribute('data-anio')), {credentials: 'same-origin'}).catch(function () { });
                                        if (ov.parentNode) ov.parentNode.removeChild(ov); mostrar();
                                    };
                                    bt.onclick = cerrar;
                                    ov.addEventListener('click', function (e) { if (e.target === ov) cerrar(); });
                                }
                                mostrar();
                            })
                            .catch(function () { });
                    })();
                    // Calendario del anio (vacaciones): el mismo fragmento que Mi panel de vacaciones; los botones de anio recargan solo la tarjeta
                    (function () {
                        var cont = document.getElementById('mdCalendario');
                        function pedir(anio) {
                            fetch('PRO_MiDiaBloque.jsp?b=calendario' + (anio ? '&anio=' + anio : ''), {credentials: 'same-origin'})
                                .then(function (r) { return r.status === 200 ? r.text() : ''; })
                                .then(function (h) { if (h && h.trim()) { cont.innerHTML = h; ponerGrip(cont); cont.style.display = ''; } })
                                .catch(function () { });
                        }
                        if (cont) {
                            cont.addEventListener('click', function (e) {
                                var a = e.target.closest ? e.target.closest('[data-vh-anio]') : null;
                                if (a && !a.classList.contains('disabled')) pedir(a.getAttribute('data-vh-anio'));
                            });
                            pedir(null);
                        }
                    })();
                    cargar('pendientes', 'mdPendientes');
                    ['novedades', 'movilizacion', 'tickets', 'vacaciones', 'misclases', 'anticipos', 'equipo', 'ticketsdia', 'ausentes', 'clasesequipo', 'agendalegal', 'aniversarios', 'cumpleanos', 'usados', 'accesos'].forEach(function (b) { cargar(b, 'md_' + b); });
                })();
                </script>
                <!-- ===== Seccion TODO (proyectos/tareas): oculta mientras el modulo no se use. Cambiar display:none para reactivar ===== -->
                <div id="bloqueTodo" style="display:none">
                <div class="row mt-4">
                    <div class="col-lg-7 mb-lg-0 mb-4">
                        <div class="card z-index-2 h-100">
                            <div class="card-header pb-0 pt-3 bg-transparent">
                                <!--<h6 class="text-capitalize">Lista de tareas asignadas </h6>-->
                                <p><%=roltodo%></p>
                                <p class="text-sm mb-0">
                                    <i class="fa fa-arrow-up text-success"></i>
                                    <span class="font-weight-bold">Lista de tareas </span> asignadas
                                </p>
                            </div>
                            <div class="card-body p-3">
                                <!--              <div class="chart">
                                                <canvas id="chart-line" class="chart-canvas" height="300"></canvas>
                                              </div>-->
                                <div class="table-responsive overflow-auto" style="max-height: 400px;">
                                    <% if((departamento.equals("TECNOLOGÍA") || COMUN.PermisoHelper.tiene(session, "SUPERADMIN_ACCESO_TOTAL")) && COMUN.PermisoHelper.tiene(session, "SOPORTES_ACCESO")){%>
                                    <table class="table align-items-center ">
                                        <button type="#" class="btn btn-success"  href="">
                                            <a class="nav-link " href="../Soportes/SOP_ListaTickets.jsp">
                                                <i class="fa fa-eye" aria-hidden="true">  </i>    ver todas las solicitudes </a>
                                        </button>
                                        <thead>
                                            <tr class="success">

                                                <th class="text-center">Fecha / Equipo / Prioridad</th>
                                                <th class="text-center">Soporte</th>
                                                <th class="text-center">Usuario</th>
                                                <th class="text-center">Atender</th>

                                            </tr>
                                        </thead>
                                        <tbody>


                                            <%  
                              try{
                                  DriverManager.registerDriver(new oracle.jdbc.driver.OracleDriver());
                                  Connection cn4 = DriverManager.getConnection(url, user, pass);
                                  String sql4 ="";
                                  sql4 = "select  a.fecha_solicitud, b.marca, b.modelo,b.fechacompra, a.soporte, a.prioridad, a.estado, a.idsoporte, c.apellidos, c.nombre from sop_soporte_cab a , inv_equipos b, usuario c where a.idequipo = b.idinvequipo and a.estado = 'PENDIENTE'   and a.idusuario = c.idusuario order by 1 desc";
                          //         if(roltodo.equals("JEFE")){
                          //           sql4 = "SELECT to_char(B.FECHAHORAASIG, 'DD-MM-YY'),to_char(b.FECHAFIN, 'DD-MM-YY'),to_char(b.FECHALEGAL, 'DD-MM-YY') ,a.CLIENTE, "
                          //                   + "b.TRABAJO, b.ESTTRAB,b.IDTODOCAB ,b.IDJEFEASIG, C.NOMBRE||' '||C.APELLIDOS, b.idtodocabgrupo from cliente a,TODOCABTRAB b , USUARIO C "
                          //                   + "where a.IDCLIENTE = b.IDCLIENTE and b.ESTADO = 'A' and (b.IDUSUARIO= "+codigo+" or b.IDJEFEASIG= "+codigo+") and b.ESTTRAB = 'P' and b.IDJEFEASIG=C.IDUSUARIO  order by 7 DESC";
                          //        }else if(roltodo.equals("ASISTENTE")){
                          //           sql4 = "SELECT to_char(B.FECHAHORAASIG, 'DD-MM-YY'),to_char(b.FECHAFIN, 'DD-MM-YY'),to_char(b.FECHALEGAL, 'DD-MM-YY') ,a.CLIENTE, b.TRABAJO, b.ESTTRAB,b.IDTODOCAB "
                          //             + " from cliente a,(SELECT DISTINCT B.IDTODOCABTRAB, A.IDTODOCAB, A.IDUSUARIO, A.DESCRIPCION, A.TRABAJO, "
                          //             + " A.FECHAINCIO, A.FECHAFIN, A.FECHAHORAASIG, A.FECHALEGAL, A.FECHACONTRATO, A.IDCLIENTE, A.ESTADO, A.COMENTARIO, A.IDTODOAREA, A.ESTTRAB, A.IDTODOCABGRUPO "
                          //             + " FROM TODOCABTRAB A,TODODETTRAB B, TODOASIGTAREA C WHERE A.IDTODOCAB = B.IDTODOCABTRAB AND B.IDTODODET = C.IDTODODETTRAB "
                          //             + " AND C.IDUSUARIO = "+codigo+" ) b where a.IDCLIENTE = b.IDCLIENTE and b.ESTADO = 'A' and b.ESTTRAB = 'P' order by 7 DESC";
                          //        }
                                  PreparedStatement st4 = cn4.prepareStatement(sql4);
                                  ResultSet rs4 = st4.executeQuery();       
                              while (rs4.next()) {%>


                                            <%
                                                String prioridad4 = rs4.getString(6);
                                                String badgePrioridad4 = "bg-secondary";
                                                if ("Alta".equalsIgnoreCase(prioridad4)) { badgePrioridad4 = "bg-danger"; }
                                                else if ("Media".equalsIgnoreCase(prioridad4)) { badgePrioridad4 = "bg-warning text-dark"; }
                                            %>
                                            <tr<%= "Alta".equalsIgnoreCase(prioridad4) ? " class=\"table-danger\"" : "" %>>
                                                <td>
                                                    <div class="text-center">
                                                        <h6 class="text-sm mb-0"><%= String.valueOf(rs4.getString(1))%></h6>
                                                        <p class="text-xs mb-1"><%= String.valueOf(rs4.getString(2))%> <%= String.valueOf(rs4.getString(3))%></p>
                                                        <span class="badge <%=badgePrioridad4%>"><%=prioridad4%></span>
                                                    </div>
                                                </td>
                                                <td style="max-width:260px;">
                                                    <p class="text-xs font-weight-bold mb-0 text-truncate" style="max-width:240px;" title="<%=rs4.getString(5)%>">
                                                        <%=rs4.getString(5)%>
                                                    </p>
                                                </td>
                                                <td>
                                                    <div class="text-center">
                                                        <h6 class="text-sm mb-0"><%= String.valueOf(rs4.getString(10))%></h6>
                                                        <h5 class="text-sm mb-0"><%= String.valueOf(rs4.getString(9))%></h5>
                                                    </div>
                                                </td>
                                                <td class="align-middle">
                                                    <a href="../Soportes/SOP_AtenderTicket.jsp?idSolicitud=<%= urlEnc(rs4.getString(8))%>" class="btn btn-sm btn-warning mb-0 d-none d-lg-block "> Atender</a>
                                                </td>
                                            </tr>

                                            <%}%>

                                            <!--inicio de registro-->
                                            <!--                  <tr>
                                                                <td class="w-30">
                                                                  <div class="d-flex px-2 py-1 align-items-center">
                                                                    <div>
                                                                        <img src="../assets/img/icons/flags/BR.png" alt="Country flag">
                                                                    </div>
                                                                    <div class="ms-4">
                                                                      <p class="text-xs font-weight-bold mb-0">Devolucion IVA exportador</p>
                                                                      <h6 class="text-sm mb-0">Balseca</h6>
                                                                    </div>
                                                                  </div>
                                                                </td>
                                                                <td>
                                                                  <div class="text-center">
                                                                    <p class="text-xs font-weight-bold mb-0">Fecha Inicio:</p>
                                                                    <h6 class="text-sm mb-0">12 Agosto 2023</h6>
                                                                  </div>
                                                                </td>
                                                                <td>
                                                                  <div class="text-center">
                                                                    <p class="text-xs font-weight-bold mb-0">Avance:</p>
                                                                    <h6 class="text-sm mb-0">5%</h6>
                                                                  </div>
                                                                </td>
                                                                <td class="align-middle text-sm">
                                                                  <div class="col text-center">
                                                                    <p class="text-xs font-weight-bold mb-0">Fecha Fin:</p>
                                                                    <h6 class="text-sm mb-0">31 Octubre 2023</h6>
                                                                  </div>
                                                                </td>
                                                              </tr>-->
                                            <!--fin de registro-->
                                        </tbody>
                                    </table>
                                    <% rs4.close();
                                  st4.close();
                                  cn4.close();
                                  }catch(Exception e){
                                    e.printStackTrace();
                            } 
                            }%>

                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-5">
                        <div class="card card-carousel overflow-hidden h-100 p-0">
                            <div id="carouselExampleCaptions" class="carousel slide h-100" data-bs-ride="carousel">
                                <div class="carousel-inner border-radius-lg h-100">
                                    <div class="carousel-item h-100 active" style="background-image: url('../assets/img/carousel-1.jpg');
                                         background-size: cover;">
                                        <div class="carousel-caption d-none d-md-block bottom-0 text-start start-0 ms-5">
                                            <div class="icon icon-shape icon-sm bg-white text-center border-radius-md mb-3">
                                                <i class="ni ni-camera-compact text-dark opacity-10"></i>
                                            </div>
                                            <h5 class="text-white mb-1">Panel de control</h5>
                                            <p>Ahora puedes ver el avance de tus tareas junto con tus colegas, con la nueva vista de gráficos.</p>
                                        </div>
                                    </div>
                                    <div class="carousel-item h-100" style="background-image: url('../assets/img/carousel-2.jpg');
                                         background-size: cover;">
                                        <div class="carousel-caption d-none d-md-block bottom-0 text-start start-0 ms-5">
                                            <div class="icon icon-shape icon-sm bg-white text-center border-radius-md mb-3">
                                                <i class="ni ni-bulb-61 text-dark opacity-10"></i>
                                            </div>
                                            <h5 class="text-white mb-1">Indicadores de avance</h5>
                                            <p>Gestionar tus tareas y medir tu rendimiento con los indicadores.</p>
                                        </div>
                                    </div>
                                    <div class="carousel-item h-100" style="background-image: url('../assets/img/carousel-3.jpg');
                                         background-size: cover;">
                                        <div class="carousel-caption d-none d-md-block bottom-0 text-start start-0 ms-5">
                                            <div class="icon icon-shape icon-sm bg-white text-center border-radius-md mb-3">
                                                <i class="ni ni-trophy text-dark opacity-10"></i>
                                            </div>
                                            <h5 class="text-white mb-1">Si lo que necesitas es terminar tus tareas más rápido!</h5>
                                            <p>No dudes en visitar nuestro tutorial.</p>
                                        </div>
                                    </div>
                                </div>
                                <button class="carousel-control-prev w-5 me-3" type="button" data-bs-target="#carouselExampleCaptions" data-bs-slide="prev">
                                    <span class="carousel-control-prev-icon" aria-hidden="true"></span>
                                    <span class="visually-hidden">Previous</span>
                                </button>
                                <button class="carousel-control-next w-5 me-3" type="button" data-bs-target="#carouselExampleCaptions" data-bs-slide="next">
                                    <span class="carousel-control-next-icon" aria-hidden="true"></span>
                                    <span class="visually-hidden">Next</span>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="row mt-4">
                    <div class="col-lg-7 mb-lg-0 mb-4">
                        <div class="card ">
                            <div class="card-header pb-0 p-3">
                                <div class="d-flex justify-content-between">
                                    <h6 class="mb-2">Lista de proyectos en General DEFINIR</h6>
                                    <p><%=roltodo%></p>
                                </div>
                            </div>
                            <div class="table-responsive overflow-auto" style="max-height: 400px;">
                                <table class="table align-items-center ">

                                    <thead>
                                        <tr class="success">
                                            <th class="text-center">Cliente</th>

                                            <th class="text-center">Jefe Asignado</th>
                                            <th class="text-center">Fecha</th>
                                            <!--                <th class="text-center">Fecha Inicio</th>-->
                                            <th class="text-center">Avance</th>  
                                            <!--<th class="text-center">Fecha Fin</th>-->


                                        </tr> 
                                    </thead>
                                    <tbody>


                                        <%  
                          try{
                              DriverManager.registerDriver(new oracle.jdbc.driver.OracleDriver());
                              Connection cn4 = DriverManager.getConnection(url, user, pass);
                              String sql4 ="";
                               if(roltodo.equals("JEFE")||roltodo.equals("CONTRALOR")){
                                 sql4 = "SELECT to_char(B.FECHAHORAASIG, 'DD-MM-YY'),to_char(b.FECHAFIN, 'DD-MM-YY'),to_char(b.FECHALEGAL, 'DD-MM-YY') ,a.CLIENTE, "
                                         + "b.TRABAJO, b.ESTTRAB,b.IDTODOCAB ,b.IDJEFEASIG, C.NOMBRE||' '||C.APELLIDOS, b.idtodocabgrupo, d.tarea, d.id_todo_cab_tareas  from cliente a,TODOCABTRAB b , USUARIO C , todo_cab_tareas d "
                                         + "where a.IDCLIENTE = b.IDCLIENTE and b.ESTADO = 'A' and (b.IDUSUARIO= "+codigo+" or b.IDJEFEASIG= "+codigo+") and b.ESTTRAB "+EstTrab+" and b.IDJEFEASIG=C.IDUSUARIO and b.idcabtarea = d.id_todo_cab_tareas order by 7 DESC";
                              }else if(roltodo.equals("ASISTENTE")||roltodo.equals("JEFE")){
                                 sql4 = "SELECT to_char(B.FECHAHORAASIG, 'DD-MM-YY'),to_char(b.FECHAFIN, 'DD-MM-YY'),to_char(b.FECHALEGAL, 'DD-MM-YY') ,a.CLIENTE, b.TRABAJO, b.ESTTRAB,b.IDTODOCAB "
                                   + " from cliente a,(SELECT DISTINCT B.IDTODOCABTRAB, A.IDTODOCAB, A.IDUSUARIO, A.DESCRIPCION, A.TRABAJO, "
                                   + " A.FECHAINCIO, A.FECHAFIN, A.FECHAHORAASIG, A.FECHALEGAL, A.FECHACONTRATO, A.IDCLIENTE, A.ESTADO, A.COMENTARIO, A.IDTODOAREA, A.ESTTRAB, A.IDTODOCABGRUPO "
                                   + " FROM TODOCABTRAB A,TODODETTRAB B, TODOASIGTAREA C WHERE A.IDTODOCAB = B.IDTODOCABTRAB AND B.IDTODODET = C.IDTODODETTRAB "
                                   + " AND C.IDUSUARIO = "+codigo+" ) b where a.IDCLIENTE = b.IDCLIENTE and b.ESTADO = 'A' and b.ESTTRAB "+EstTrab+" order by 7 DESC";
                              }
                              PreparedStatement st4 = cn4.prepareStatement(sql4);
                              ResultSet rs4 = st4.executeQuery();       
                          while (rs4.next()) {%>


                                        <tr>

                                            <td class="w-30">
                                                <div class="d-flex px-2 py-1 align-items-center">
                                                    <div >
                                                        <a class="btn btn-xs btn-primary " href="../Proyectos/PRO_Detalle_Trabajo.jsp?idCabTrab=<%=rs4.getString(7)%>&jefeAsignado=<%= String.valueOf(rs4.getString(9))%>&idCabTarea=<%=rs4.getString(12)%>">
                                                            <i class="fas fa-eye"></i>
                                                        </a>
                            <!--                              <a class="btn btn-xs btn-primary " href="../TODO_det_Trabajo_1.jsp?idCabTrab=<%=rs4.getString(7)%>">
                                                            <i class="fas fa-eye"></i>
                                                        </a>-->
                                                        <!--<img src="../assets/img/icons/Tareas/Tareas1.png" alt="Country flag" >-->
                                                    </div>
                                                    <div class="ms-4">
                                                        <p class="text-xs font-weight-bold mb-0">
                                                            <%--<%= String.valueOf(rs4.getString(5))%>--%>
                                                        </p>
                                                        <h6 class="text-sm mb-0"><%= String.valueOf(rs4.getString(11))%> </h6>
                            <!--                          <h6 class="text-sm mb-0"><%= String.valueOf(rs4.getString(4))%> TODOCABTRAB <%= String.valueOf(rs4.getString(7))%></h6>-->
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <div class="text-center">
                                                    <!--<p class="text-xs font-weight-bold mb-0">Jefe Asignado:</p>-->
                                                    <h6 class="text-sm mb-0"><%= String.valueOf(rs4.getString(9))%></h6>
                                                </div>
                                            </td>
                                            <td>
                                                <div class="text-center">
                                                    <!--<p class="text-xs font-weight-bold mb-0">Fecha Inicio:</p>-->
                                                    <h6 class="text-sm mb-0">Inicio: <%= String.valueOf(rs4.getString(1))%></h6>
                                                    <h6 class="text-sm mb-0">Fin: <%= String.valueOf(rs4.getString(2))%></h6>
                                                </div>
                                            </td>
                                            <td>
                                                <div class="text-center">
                                                    <!--<p class="text-xs font-weight-bold mb-0">Avance:</p>-->

                                                    <%if(rs4.getString(6).equals("P")){%>
                                                    <h6 class="text-sm mb-0"  title="El proyecto se encuentra en proceso." style="background-color: yellow">PENDIENTE</h6>
                                                    <!--<td type="text"title="El proyecto se encuentra en proceso." style="background-color: yellow"> PENDIENTE</td>-->
                                                    <%}%>
                                                    <%if(rs4.getString(6).equals("T")){%>
                                                    <h6 class="text-sm mb-0" title="Proyecto Terminado." style="background-color: #99ff66">TERMINADO</h6>
                                                    <!--<td type="text"title="Proyecto Terminado." style="background-color: #99ff66">  TERMINADO</td>-->
                                                    <%}%>
                                                    <%if(rs4.getString(6).equals("A")){%>
                                                    <h6 class="text-sm mb-0" title="Proyecto Atrasado." style="background-color: #ff9999">ATRASADO</h6>
                                                    <!--<td type="text"title="Proyecto Atrasado." style="background-color: #ff9999">  ATRASADO</td>-->
                                                    <%}%>
                                                    <%if(rs4.getString(6).equals("R")){%>
                                                    <h6 class="text-sm mb-0"  title="Proyecto Reversado." style="background-color: #ff5722">REVERSADO</h6>
                                                    <!--<td type="text"title="Proyecto Reversado." style="background-color: #ff5722">  REVERSADO</td>-->
                                                    <%}%>
                                                    <%if(rs4.getString(6).equals("I")){%>
                                                    <h6 class="text-sm mb-0"  title="Proyecto Reversado." style="background-color: #ff5722">INACTIVO</h6>
                                                    <!--<td type="text"title="Proyecto Reversado." style="background-color: #ff5722">  REVERSADO</td>-->
                                                    <%}%>
                                                </div>
                                            </td>
                                            <td class="align-middle text-sm">
                                                <div class="col text-center">
                                                    <!--<p class="text-xs font-weight-bold mb-0">Fecha Fin:</p>-->
                                                    <!--<h6 class="text-sm mb-0"><%= String.valueOf(rs4.getString(2))%></h6>-->
                                                </div>
                                            </td>
                                        </tr>

                                        <%}%>

                                        <!--inicio de registro-->
                                        <!--                  <tr>
                                                            <td class="w-30">
                                                              <div class="d-flex px-2 py-1 align-items-center">
                                                                <div>
                                                                    <img src="../assets/img/icons/flags/BR.png" alt="Country flag">
                                                                </div>
                                                                <div class="ms-4">
                                                                  <p class="text-xs font-weight-bold mb-0">Devolucion IVA exportador</p>
                                                                  <h6 class="text-sm mb-0">Balseca</h6>
                                                                </div>
                                                              </div>
                                                            </td>
                                                            <td>
                                                              <div class="text-center">
                                                                <p class="text-xs font-weight-bold mb-0">Fecha Inicio:</p>
                                                                <h6 class="text-sm mb-0">12 Agosto 2023</h6>
                                                              </div>
                                                            </td>
                                                            <td>
                                                              <div class="text-center">
                                                                <p class="text-xs font-weight-bold mb-0">Avance:</p>
                                                                <h6 class="text-sm mb-0">5%</h6>
                                                              </div>
                                                            </td>
                                                            <td class="align-middle text-sm">
                                                              <div class="col text-center">
                                                                <p class="text-xs font-weight-bold mb-0">Fecha Fin:</p>
                                                                <h6 class="text-sm mb-0">31 Octubre 2023</h6>
                                                              </div>
                                                            </td>
                                                          </tr>-->
                                        <!--fin de registro-->
                                    </tbody>
                                </table>
                                <% rs4.close();
                              st4.close();
                              cn4.close();
                              }catch(Exception e){
                                e.printStackTrace();
                              }%>  
                            </div>
                        </div>
                        <div >

                            <!--para borrar-->   

                        </div>
                    </div>
                    <%if(COMUN.PermisoHelper.tiene(session, "SUPERADMIN_ACCESO_TOTAL")||departamento.equals("MARKETING")||departamento.equals("TECNOLOGÍA")){%>
                    <div class="col-lg-5">
                        <div class="card">
                            <div class="card-header pb-0 p-3">
                                <h6 class="mb-0">Atender notificaciones</h6>

                            </div>


                            <div class="card-body p-3">
                                <ul class="list-group">
                                    <!--                <li class="list-group-item border-0 d-flex justify-content-between ps-0 mb-2 border-radius-lg">
                                                      <div class="d-flex align-items-center">
                                                        <div class="icon icon-shape icon-sm me-3 bg-gradient-dark shadow text-center">
                                                          <i class="ni ni-mobile-button text-white opacity-10"></i>
                                                        </div>
                                                        <div class="d-flex flex-column">
                                                          <h6 class="mb-1 text-dark text-sm">Arturs Audit Global</h6>
                                                          <span class="text-xs">250 in stock, <span class="font-weight-bold">346+ sold</span></span>
                                                        </div>
                                                      </div>
                                                      <div class="d-flex">
                                                        <button class="btn btn-link btn-icon-only btn-rounded btn-sm text-dark icon-move-right my-auto"><i class="ni ni-bold-right" aria-hidden="true"></i></button>
                                                      </div>
                                                    </li>-->
                                    <div class="table-responsive p-0">
                                        <table class="table align-items-center justify-content-center mb-0"  id= "example"> 
                                            <thead>
                                                <tr>
                                                    <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Ejecutivo</th>
                                                    <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7">Fecha</th>
                                                    <!--<th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7 ps-2">Fecha Notificación</th>-->
                                                    <!--<th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7 ps-2">Solicitante</th>-->
                                                    <!--<th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7 ps-2">Jefe Inmediato</th>-->
                                                    <!--<th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7 ps-2">Estado</th>-->
                                                    <th class="text-uppercase text-secondary text-xxs font-weight-bolder opacity-7 ps-2">Asignación</th>
                                                    <th class="text-uppercase text-secondary text-xxs font-weight-bolder text-center opacity-7 ps-2">Marketing</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <% String solicitudes =""; 
                                
                                                    try{
                                                      DriverManager.registerDriver(new oracle.jdbc.driver.OracleDriver());
                                                      Connection cna1 = DriverManager.getConnection(url, user, pass);               
                        //                                  sqlAtrasosALL = "select a.id_usuario,c.nombre, c.apellidos ,to_char(A.fecha_notificacion, 'DD/MON/YYYY'), b.descripcion, to_char(fecha_notificacion, 'HH24:MI') from rep_biom_atraso a, reg_biom_motivo b, usuario c  where a.id_rep_biom_motivo = b.id_biom_motivo and a.id_usuario = c.idusuario and a.estado = 'A' order by 4 desc";
                        //                                    sqlAtrasosALL ="WITH RankedAtrasos AS ( SELECT c.apellidos,  a.id_usuario, c.nombre,TO_CHAR(a.fecha_notificacion, 'MM/YYYY') AS mes_y_anio_notificacion, b.descripcion,TO_CHAR(a.fecha_notificacion, 'HH24:MI') AS hora_notificacion, ROW_NUMBER() OVER (PARTITION BY a.id_usuario ORDER BY a.fecha_notificacion DESC) AS rn, COUNT(*) OVER (PARTITION BY a.id_usuario) AS total_atrasos FROM rep_biom_atraso a INNER JOIN reg_biom_motivo b ON a.id_rep_biom_motivo = b.id_biom_motivo INNER JOIN  usuario c ON a.id_usuario = c.idusuario WHERE a.estado = 'A' AND a.fecha_notificacion < CURRENT_TIMESTAMP) SELECT apellidos,  id_usuario, nombre,  mes_y_anio_notificacion, descripcion, hora_notificacion,total_atrasos FROM  RankedAtrasos WHERE   rn = 1 ORDER BY  mes_y_anio_notificacion DESC";
                         solicitudes = "select  a.apellidos, a.nombres, TO_CHAR(a.fecha_ingreso, 'DD/MM/YYYY') ,b.nombre, b.apellidos,TO_CHAR(a.fecha_notificacion, 'DD/MM/YYYY HH24:MI') , a.compania,a.rol, a.actividades,  a.estado, a.idnotificaciones, a.jefe_inmediato, a.observaciones, a.kit_mk FROM adm_notificaciones a INNER JOIN usuario b ON a.id_usuario_solicitante = b.idusuario WHERE   a.estado = 'PENDIENTE' ";
                                                      PreparedStatement sta1 = cna1.prepareStatement(solicitudes);
                                                      ResultSet rsa1 = sta1.executeQuery();       
                                                   while (rsa1.next()) {
                                                %>
                                                <tr>

                                                    <td>
                                                        <div class="d-flex px-2">
                                                            <div>
                                                                <img src="../assets/img/Ejecutivo.jpg" class="avatar avatar-sm rounded-circle me-2" alt="spotify">
                                                            </div>
                                                            <div class="my-auto">
                                                                <h6 class="mb-0 text-sm"><%=rsa1.getString(1)%> <%=rsa1.getString(2)%> </h6>
                                                                <p class="text-xs text-secondary mb-0"> <%=rsa1.getString(9)%></p>
                                                                <p class="text-xs text-secondary mb-0"> <b><%=rsa1.getString(7)%></b></p>
                                                                <p class="text-xs text-secondary mb-0"> Rol: <%=rsa1.getString(8)%></p>
                                                                <p class="text-xs text-secondary mb-0"> <b> <%=rsa1.getString(13)%></b></p>
                                                                <p class="text-xs text-secondary mb-0"> <b>Kit merchandising: </b> <b class="text-xs text-warning mb-0">  <%=rsa1.getString(14)%></b></p>
                                                            </div>
                                                        </div>
                                                    </td>
                                                    <td>
                                                        <p class="text-sm font-weight-bold mb-0">Ingreso: <%=rsa1.getString(3)%> </p>
                                                        <p class="text-sm font-weight-bold mb-0">Solicitud: <%=rsa1.getString(6)%> </p>
                                                        <p class="text-xs text-secondary mb-0"> Solicitante: <%=rsa1.getString(5)%></p>
                                                        <p class="text-xs text-secondary mb-0"> <b> Jefe: <%=rsa1.getString(12)%></b></p>
                                                    </td>
                                                    <!--                                                    <td>
                                                                                                            <span class="text-xs font-weight-bold"><%=rsa1.getString(6)%></span>
                                                                                                        </td>-->

                                                    <!--                                                    <td>
                                                                                                            <span class="text-xs font-weight-bold">Solicitante: <%=rsa1.getString(12)%></span>
                                                                                                        </td>-->
                                                    <!--                                                    <td>
                                                                                                            <span class="text-xs font-weight-bold"><%=rsa1.getString(10)%></span>
                                                                                                        </td>-->
                                                    <!--                      <td class="align-middle text-center">
                                                                            <div class="d-flex align-items-center justify-content-center">
                                                                              <span class="me-2 text-xs font-weight-bold"> </span>
                                                                              <span class="text-xs font-weight-bold"><%=rsa1.getString(6)%></span>
                                                                            </div>
                                                                             </td>-->
                                                    <td class="align-middle">
                                                        <%if(usuario.equals("uparrales")){%>
                                                        <%}else if(rsa1.getString(10).equals("PENDIENTE")||apellidos.equals("Varas Herrera")){%>
                                                        <a href="../Proyectos/PRO_AtenderNotificacion.jsp?idNotificacion=<%= rsa1.getString(11)%>" 
                                                           class="btn btn-sm mb-0 btn-outline-warning btn-round d-flex align-items-center">
                                                            <i class="fas fa-clipboard-check me-2" style="font-size: 14px;"></i>
                                                            Atender
                                                        </a>
                                                        <%}%>
                                                    </td>
                                                    <td class="align-middle">
                                                        <%if(rsa1.getString(14).equals("SI")){%>
                                                        <button class="btn btn-link text-primary mb-0">
                                                            <a href="../kit_mk_entregado?idNotificacion=<%= rsa1.getString(11)%>">Kit Entregado <i  class="fa fa-chevron-down text-xs"></i> </a>
                                                        </button>
                                                        <%}else if(rsa1.getString(10).equals("ENTREGADO")){%>

                                                        <%}%>
                                                    </td>
                                                </tr>
                                                <%
                                              } rsa1.close();
                                            sta1.close();
                                            cna1.close();
                                         }catch(Exception e){
                                            e.printStackTrace();
                                         }%>




                                            <td>

                                                <br>
                                                <br>
                                            </td>

                                            </tbody>
                                        </table>
                                    </div>
                                    <li class="list-group-item border-0 d-flex justify-content-between ps-0 mb-2 border-radius-lg">
                                        <div class="d-flex align-items-center">
                                            <div class="icon icon-shape icon-sm me-3 bg-gradient-danger shadow text-center">
                                                <i class="ni ni-bell-55 text-white opacity-10"></i>
                                                <!--<i class="ni ni-tag text-white opacity-10"></i>-->
                                            </div>
                                            <div class="d-flex flex-column">
                                                <button class="btn btn-link text-secondary mb-0">
                                                    <a href="../Proyectos/PRO_Notificaciones.jsp">
                                                        <h6 class="mb-1 text-dark text-sm"></h6>
                                                        <span class="text-xs">Ver todas las notificaciones, <span class="font-weight-bold">aprobadas y pendientes</span></span>

                                                </button>


                                            </div>
                                        </div>
                                        <div class="d-flex">
                                            <button class="btn btn-link btn-icon-only btn-rounded btn-sm text-dark icon-move-right my-auto"><i class="ni ni-bold-right" aria-hidden="true"></i></button>
                                        </div>
                                    </li>
                                    <li class="list-group-item border-0 d-flex justify-content-between ps-0 mb-2 border-radius-lg">
                                        <div class="d-flex align-items-center">
                                            <div class="icon icon-shape icon-sm me-3 bg-gradient-dark shadow text-center">
                                                <i class="ni ni-tag text-white opacity-10"></i>
                                            </div>
                                            <div class="d-flex flex-column">
                                                <h6 class="mb-1 text-dark text-sm">Buadnet S.A.</h6>
                                                <span class="text-xs">123 closed, <span class="font-weight-bold">15 open</span></span>
                                            </div>
                                        </div>
                                        <div class="d-flex">
                                            <button class="btn btn-link btn-icon-only btn-rounded btn-sm text-dark icon-move-right my-auto"><i class="ni ni-bold-right" aria-hidden="true"></i></button>
                                        </div>
                                    </li>
                                    <li class="list-group-item border-0 d-flex justify-content-between ps-0 mb-2 border-radius-lg">
                                        <div class="d-flex align-items-center">
                                            <div class="icon icon-shape icon-sm me-3 bg-gradient-info shadow text-center">
                                                <a href="../PCN_ListadoUsuario.jsp" class="btn btn-link btn-icon-only btn-rounded btn-sm text-dark icon-move-right my-auto">

                                                    <i class="ni ni-single-02 text-white opacity-10"></i>
                                                </a>
                                            </div>
                                            <div class="d-flex flex-column">
                                                <h6 class="mb-1 text-dark text-sm">Crear nuevo usuario</h6>
                                                <span class="text-xs">Accede al formulario para registrar un nuevo usuario</span>
                                            </div>
                                        </div>

                                        <div class="d-flex">
                                            <a href="../PCN_ListadoUsuario.jsp" class="btn btn-link btn-icon-only btn-rounded btn-sm text-dark icon-move-right my-auto">
                                                <i class="ni ni-bold-right" aria-hidden="true"></i>
                                            </a>
                                        </div>
                                    </li>




                                    <!--                <li class="list-group-item border-0 d-flex justify-content-between ps-0 border-radius-lg">
                                                      <div class="d-flex align-items-center">
                                                        <div class="icon icon-shape icon-sm me-3 bg-gradient-dark shadow text-center">
                                                          <i class="ni ni-satisfied text-white opacity-10"></i>
                                                        </div>
                                                        <div class="d-flex flex-column">
                                                          <h6 class="mb-1 text-dark text-sm">Happy users</h6>
                                                          <span class="text-xs font-weight-bold">+ 430</span>
                                                        </div>
                                                      </div>
                                                      <div class="d-flex">
                                                        <button class="btn btn-link btn-icon-only btn-rounded btn-sm text-dark icon-move-right my-auto"><i class="ni ni-bold-right" aria-hidden="true"></i></button>
                                                      </div>
                                                    </li>-->
                                </ul>
                            </div>
                        </div>
                    </div>
                    <%}%>

                </div>
                </div>
                <!--FIN DEL TODO-->

                <footer class="footer pt-3  ">
                    <div class="container-fluid">
                        <div class="row align-items-center justify-content-lg-between">
                            <div class="col-lg-6 mb-lg-0 mb-4">
                                <div class="copyright text-center text-sm text-muted text-lg-start">
                                    © <script>
                                        document.write(new Date().getFullYear())
                                    </script>,
                                    Creado  <i class="fa fa-clock"></i> por
                                    <a href="https://www.overclocking.com.ec" class="font-weight-bold" target="_blank">Overclocking</a>
                                    for a better web.
                                    <b>   <%Date  fecha = new Date();%> </b>
                                    <%=fecha%>


                                </div>
                            </div>
                            <div class="col-lg-6">
                                <ul class="nav nav-footer justify-content-center justify-content-lg-end">
                                    <li class="nav-item">
                                        <a href="#" class="nav-link text-muted" target="_blank"></a>
                                    </li>
                                    <li class="nav-item">
                                        <a href="#" class="nav-link text-muted" target="_blank"></a>
                                    </li>
                                    <li class="nav-item">
                                        <a href="" class="nav-link text-muted" target="_blank"></a>
                                    </li>
                                    <li class="nav-item">
                                        <a href="#" class="nav-link pe-0 text-muted" target="_blank"></a>
                                    </li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </footer>
            </div>
        </main>
        <div class="fixed-plugin">
            <a class="fixed-plugin-button text-dark position-fixed px-3 py-2">
                <i class="fa fa-cog py-2"> </i>
            </a>
            <div class="card shadow-lg">
                <div class="card-header pb-0 pt-3 ">
                    <div class="float-start">
                        <h5 class="mt-3 mb-0">Configuración</h5>
                        <p>Cambia los tonos de color.</p>
                    </div>
                    <div class="float-end mt-4">
                        <button class="btn btn-link text-dark p-0 fixed-plugin-close-button">
                            <i class="fa fa-close"></i>
                        </button>
                    </div>
                    <!-- End Toggle Button -->
                </div>
                <hr class="horizontal dark my-1">
                <div class="card-body pt-sm-3 pt-0 overflow-auto">
                    <!-- Sidebar Backgrounds -->
                    <div>
                        <h6 class="mb-0">Sidebar Colors</h6>
                    </div>
                    <a href="javascript:void(0)" class="switch-trigger background-color">
                        <div class="badge-colors my-2 text-start">
                            <span class="badge filter bg-gradient-primary active" data-color="primary" onclick="sidebarColor(this)"></span>
                            <span class="badge filter bg-gradient-dark" data-color="dark" onclick="sidebarColor(this)"></span>
                            <span class="badge filter bg-gradient-info" data-color="info" onclick="sidebarColor(this)"></span>
                            <span class="badge filter bg-gradient-success" data-color="success" onclick="sidebarColor(this)"></span>
                            <span class="badge filter bg-gradient-warning" data-color="warning" onclick="sidebarColor(this)"></span>
                            <span class="badge filter bg-gradient-danger" data-color="danger" onclick="sidebarColor(this)"></span>
                        </div>
                    </a>
                    <!-- Sidenav Type -->
                    <!--        <div class="mt-3">
                              <h6 class="mb-0">Sidenav Type</h6>
                              <p class="text-sm">Choose between 2 different sidenav types.</p>
                            </div>
                            <div class="d-flex">
                              <button class="btn bg-gradient-primary w-100 px-3 mb-2 active me-2" data-class="bg-white" onclick="sidebarType(this)">White</button>
                              <button class="btn bg-gradient-primary w-100 px-3 mb-2" data-class="bg-default" onclick="sidebarType(this)">Dark</button>
                            </div>
                            <p class="text-sm d-xl-none d-block mt-2">You can change the sidenav type just on desktop view.</p>-->
                    <!-- Navbar Fixed -->
                    <div class="d-flex my-3">
                        <h6 class="mb-0">Navbar Fixed</h6>
                        <div class="form-check form-switch ps-0 ms-auto my-auto">
                            <input class="form-check-input mt-1 ms-auto" type="checkbox" id="navbarFixed" onclick="navbarFixed(this)">
                        </div>
                    </div>
                    <hr class="horizontal dark my-sm-4">
                    <div class="mt-2 mb-5 d-flex">
                        <h6 class="mb-0">Light / Dark</h6>
                        <div class="form-check form-switch ps-0 ms-auto my-auto">
                            <input class="form-check-input mt-1 ms-auto" type="checkbox" id="dark-version" onclick="darkMode(this)">
                        </div>
                    </div>
                    <!--        <a class="btn bg-gradient-dark w-100" href="https://www.creative-tim.com/product/argon-dashboard">Free Download</a>
                            <a class="btn btn-outline-dark w-100" href="https://www.creative-tim.com/learning-lab/bootstrap/license/argon-dashboard">View documentation</a>
                            <div class="w-100 text-center">
                              <a class="github-button" href="https://github.com/creativetimofficial/argon-dashboard" data-icon="octicon-star" data-size="large" data-show-count="true" aria-label="Star creativetimofficial/argon-dashboard on GitHub">Star</a>
                              <h6 class="mt-3">Thank you for sharing!</h6>
                              <a href="https://twitter.com/intent/tweet?text=Check%20Argon%20Dashboard%20made%20by%20%40CreativeTim%20%23webdesign%20%23dashboard%20%23bootstrap5&amp;url=https%3A%2F%2Fwww.creative-tim.com%2Fproduct%2Fargon-dashboard" class="btn btn-dark mb-0 me-2" target="_blank">
                                <i class="fab fa-twitter me-1" aria-hidden="true"></i> Tweet
                              </a>
                              <a href="https://www.facebook.com/sharer/sharer.php?u=https://www.creative-tim.com/product/argon-dashboard" class="btn btn-dark mb-0 me-2" target="_blank">
                                <i class="fab fa-facebook-square me-1" aria-hidden="true"></i> Share
                              </a>-->
                </div>
            </div>
        </div>
    </div>
    <!--   Core JS Files   -->
    <script src="../assets/js/core/popper.min.js"></script>
    <script src="../assets/js/core/bootstrap.min.js"></script>
    <script src="../assets/js/plugins/perfect-scrollbar.min.js"></script>
    <script src="../assets/js/plugins/smooth-scrollbar.min.js"></script>
    <script src="../assets/js/plugins/chartjs.min.js"></script>
    <script>
                                var ctx1 = document.getElementById("chart-line").getContext("2d");

                                var gradientStroke1 = ctx1.createLinearGradient(0, 230, 0, 50);

                                gradientStroke1.addColorStop(1, 'rgba(94, 114, 228, 0.2)');
                                gradientStroke1.addColorStop(0.2, 'rgba(94, 114, 228, 0.0)');
                                gradientStroke1.addColorStop(0, 'rgba(94, 114, 228, 0)');
                                new Chart(ctx1, {
                                    type: "line",
                                    data: {
                                        labels: ["Ene", "Feb", "Marz", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
                                        datasets: [{
                                                label: "Mobile apps",
                                                tension: 0.4,
                                                borderWidth: 0,
                                                pointRadius: 0,
                                                borderColor: "#5e72e4",
                                                backgroundColor: gradientStroke1,
                                                borderWidth: 3,
                                                fill: true,
                                                data: [50, 40, 300, 220, 500, 250, 400, 230, 500, 300, 400, 500],
                                                maxBarThickness: 6

                                            }],
                                    },
                                    options: {
                                        responsive: true,
                                        maintainAspectRatio: false,
                                        plugins: {
                                            legend: {
                                                display: false,
                                            }
                                        },
                                        interaction: {
                                            intersect: false,
                                            mode: 'index',
                                        },
                                        scales: {
                                            y: {
                                                grid: {
                                                    drawBorder: false,
                                                    display: true,
                                                    drawOnChartArea: true,
                                                    drawTicks: false,
                                                    borderDash: [5, 5]
                                                },
                                                ticks: {
                                                    display: true,
                                                    padding: 10,
                                                    color: '#fbfbfb',
                                                    font: {
                                                        size: 11,
                                                        family: "Open Sans",
                                                        style: 'normal',
                                                        lineHeight: 2
                                                    },
                                                }
                                            },
                                            x: {
                                                grid: {
                                                    drawBorder: false,
                                                    display: false,
                                                    drawOnChartArea: false,
                                                    drawTicks: false,
                                                    borderDash: [5, 5]
                                                },
                                                ticks: {
                                                    display: true,
                                                    color: '#ccc',
                                                    padding: 20,
                                                    font: {
                                                        size: 11,
                                                        family: "Open Sans",
                                                        style: 'normal',
                                                        lineHeight: 2
                                                    },
                                                }
                                            },
                                        },
                                    },
                                });
    </script>
    
    <script>
        var win = navigator.platform.indexOf('Win') > -1;
        if (win && document.querySelector('#sidenav-scrollbar')) {
            var options = {
                damping: '0.5'
            }
            Scrollbar.init(document.querySelector('#sidenav-scrollbar'), options);
        }
    </script>
    <!-- Github buttons -->
    <script async defer src="https://buttons.github.io/buttons.js"></script>
    <!-- Control Center for Soft Dashboard: parallax effects, scripts for the example pages etc -->
    <script src="../assets/js/argon-dashboard.min.js?v=2.0.4"></script>
        <script src="../assets/js/custom-sidenav-toggle.js"></script>
    <script>
        function verificarTiempo() {
            //optener la hora actual
            var now = new Date();
            var hour = now.getHours();
            var minute = now.getMinutes();

            //verificar la hora de intervalo activo
            //
            //          en minuto final quitar uno 

            //
            //          if( hour === 08 && minute >= 00  && hour <= 08 && minute <= 50){
            //              document.getElementById("guardar").disabled = false;
            //          }else {
            //              document.getElementById("guardar").disabled = true;
            //          }
            //          


        }

        verificarTiempo();

        setInterval(verificarTiempo, 60000);

    </script>
<%-- =========================================================
     MODAL -- Generar ticket por otro ejecutivo
     Reemplaza el bloque equivalente que esta en Perfil.jsp -- aqui
     es un modal rapido para no tener que ir a Perfil cada vez.
     Postea al servlet insertSoporteGenerado (ya corregido).
     ========================================================= --%>
<% if (COMUN.PermisoHelper.tiene(session, "SOPORTES_ATENDER")) { %>
<div class="modal fade" id="modalGenerarTicketOtro" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="../insertSoporteGenerado" method="post" id="formGenTicketOtro">
                <div class="modal-header bg-gradient-warning text-white">
                    <h5 class="modal-title"><i class="fas fa-user-plus me-2"></i>Generar ticket en nombre de otro</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="text-sm text-secondary">Para generar un ticket a nombre de un ejecutivo que no suele crearlos (ej. gerencia). Se usa su equipo asignado activo automaticamente.</p>

                    <div class="form-group mb-3">
                        <label class="text-xs font-weight-bold text-uppercase">Ejecutivo</label>
                        <input type="text" id="buscarEjecutivoTk" class="form-control mb-1" placeholder="Escribe para buscar por nombre o apellido..." autocomplete="off">
                        <select name="idEjecutivo_soporteGenerado" id="selEjecutivoTk" class="form-control" required>
                            <option value="">-- Elija un ejecutivo --</option>
                            <%
                                try (java.sql.Connection cnEx = Servlets.Conexion.getConnection()) {
                                    if (cnEx != null) {
                                        try (java.sql.PreparedStatement stEx = cnEx.prepareStatement(
                                                "SELECT u.IDUSUARIO, u.NOMBRE || ' ' || u.APELLIDOS " +
                                                "FROM USUARIO u " +
                                                "WHERE UPPER(u.ESTADO) = 'A' " +
                                                "  AND EXISTS (SELECT 1 FROM INV_ASIGNACION a WHERE a.IDUSUARIO = u.IDUSUARIO AND a.ESTADO = 'A') " +
                                                "ORDER BY u.NOMBRE, u.APELLIDOS");
                                             java.sql.ResultSet rsEx = stEx.executeQuery()) {
                                            while (rsEx.next()) {
                            %>
                            <option value="<%=rsEx.getString(1)%>"><%=rsEx.getString(2)%></option>
                            <% } } } } catch (Exception e) { e.printStackTrace(); } %>
                        </select>
                        <small class="text-xxs text-muted">Solo aparecen los que tienen al menos un equipo asignado. Escribe para filtrar; Enter elige el primero de la lista.</small>
                        <script>
                        // Busqueda rapida sobre el select de ejecutivos: filtra mientras se escribe (sin tildes ni mayusculas),
                        // la lista pasa a mostrar varias filas y Enter selecciona la primera coincidencia.
                        (function () {
                            var sel = document.getElementById('selEjecutivoTk'), inp = document.getElementById('buscarEjecutivoTk');
                            if (!sel || !inp) return;
                            var todos = [];
                            for (var i = 1; i < sel.options.length; i++) todos.push({v: sel.options[i].value, t: sel.options[i].text});
                            function norm(x) { return (x || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, ''); }
                            function pintar(q) {
                                var actual = sel.value, palabras = norm(q).split(/\s+/).filter(Boolean);
                                sel.innerHTML = '';
                                var o0 = document.createElement('option'); o0.value = ''; o0.text = '-- Elija un ejecutivo --'; sel.appendChild(o0);
                                var n = 0;
                                todos.forEach(function (e) {
                                    var t = norm(e.t);
                                    if (palabras.every(function (w) { return t.indexOf(w) !== -1; })) {
                                        var o = document.createElement('option'); o.value = e.v; o.text = e.t; if (e.v === actual) o.selected = true; sel.appendChild(o); n++;
                                    }
                                });
                                sel.size = q ? Math.min(Math.max(n + 1, 2), 8) : 1;
                                if (q && n === 1) sel.selectedIndex = 1;
                            }
                            inp.addEventListener('input', function () { pintar(inp.value); });
                            inp.addEventListener('keydown', function (ev) {
                                if (ev.key === 'Enter') { ev.preventDefault(); if (sel.options.length > 1) { sel.selectedIndex = 1; sel.size = 1; } }
                                if (ev.key === 'ArrowDown' && sel.options.length > 1) { ev.preventDefault(); sel.focus(); if (sel.selectedIndex < 1) sel.selectedIndex = 1; }
                            });
                            sel.addEventListener('change', function () { if (sel.size > 1 && sel.value) { var t = sel.options[sel.selectedIndex].text; inp.value = t; sel.size = 1; } });
                            var modal = document.getElementById('modalGenerarTicketOtro');
                            if (modal) modal.addEventListener('shown.bs.modal', function () { inp.focus(); });
                            if (modal) modal.addEventListener('hidden.bs.modal', function () { inp.value = ''; pintar(''); });
                        })();
                        </script>
                    </div>

                    <div class="form-group mb-3">
                        <label class="text-xs font-weight-bold text-uppercase">Problema a reportar</label>
                        <textarea name="soporteGenerado" class="form-control" rows="4" required maxlength="2000"
                                  placeholder="Describe el problema que el ejecutivo esta reportando."></textarea>
                    </div>

                    <div class="form-group mb-0">
                        <label class="text-xs font-weight-bold text-uppercase">Prioridad</label>
                        <select name="prioridad_soporteGenerado" class="form-control" required>
                            <option value="Alta">Alta (no puede trabajar hasta que se resuelva)</option>
                            <option value="Media" selected>Media (lo retrasa pero puede seguir con otras cosas)</option>
                            <option value="Baja">Baja (mejora o consulta, no es urgente)</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn bg-gradient-warning btn-sm text-white"><i class="fas fa-paper-plane me-1"></i>Generar ticket</button>
                </div>
            </form>
        </div>
    </div>
</div>
<% } %>

<% request.setAttribute("nv_modo", "dashboard"); %><%@ include file="/_navidad.jspf" %>
</body>

</html>
