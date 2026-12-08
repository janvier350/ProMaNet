<%-- 
    Document   : LiginNew2024
    Created on : 17 ene 2024, 16:28:52
    Author     : Backup
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
   
    <head>
        <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
  <link rel="apple-touch-icon" sizes="76x76" href="assets/img/apple-icon.png">
  <link rel="icon" type="image/png" href="assets/img/favicon.png"><!-- comment -->
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
       <title>ProMaNet | Inicia Sesion </title>
     <!--     Fonts and icons     -->
  <link href="https://fonts.googleapis.com/css?family=Open+Sans:300,400,600,700" rel="stylesheet" />
  <!-- Nucleo Icons -->
  <link href="assets/css/nucleo-icons.css" rel="stylesheet" />
  <link href="assets/css/nucleo-svg.css" rel="stylesheet" />
  <!-- Font Awesome Icons -->
  <script src="https://kit.fontawesome.com/42d5adcbca.js" crossorigin="anonymous"></script>
  <!--<link href="assets/css/nucleo-svg.css" rel="stylesheet" />-->
  <!-- CSS Files -->
  <link id="pagestyle" href="assets/css/argon-dashboard.css?v=2.0.4" rel="stylesheet" />

    <body class="">
  <div class="container position-sticky z-index-sticky top-0">
    <div class="row">
      <div class="col-12">
        <!-- Navbar -->
        <nav class="navbar navbar-expand-lg blur border-radius-lg top-0 z-index-3 shadow position-absolute mt-4 py-2 start-0 end-0 mx-4">
          <div class="container-fluid">
            <a class="navbar-brand font-weight-bolder ms-lg-0 ms-3 " href="#">
              ProMaNet
            </a>
            <button class="navbar-toggler shadow-none ms-2" type="button" data-bs-toggle="collapse" data-bs-target="#navigation" aria-controls="navigation" aria-expanded="false" aria-label="Toggle navigation">
              <span class="navbar-toggler-icon mt-2">
                <span class="navbar-toggler-bar bar1"></span>
                <span class="navbar-toggler-bar bar2"></span>
                <span class="navbar-toggler-bar bar3"></span>
              </span>
            </button>
            <div class="collapse navbar-collapse" id="navigation">
              <ul class="navbar-nav mx-auto">
                <li class="nav-item">
                  <a class="nav-link d-flex align-items-center me-2 active" aria-current="page" href="#">
                    <i class="fa fa-chart-pie opacity-6 text-dark me-1"></i>
                    Avances
                  </a>
                </li>
                <li class="nav-item">
                  <a class="nav-link me-2" href="#">
                    <i class="fa fa-user opacity-6 text-dark me-1"></i>
                    Contactos
                  </a>
                </li>
                <li class="nav-item">
                  <a class="nav-link me-2" href="#">
                    <i class="fas fa-user-circle opacity-6 text-dark me-1"></i>
                    Perfil
                  </a>
                </li>
                <li class="nav-item">
                  <a class="nav-link me-2" href="#">
                    <i class="fas fa-key opacity-6 text-dark me-1"></i>
                    Panel de control
                  </a>
                </li>
              </ul>
              <ul class="navbar-nav d-lg-block d-none">
                <li class="nav-item">
                  <a href="#" class="btn btn-sm mb-0 me-1 btn-primary">Tutorial</a>
                </li>
              </ul>
            </div>
          </div>
        </nav>
        <!-- End Navbar -->
      </div>
    </div>
  </div>
  <main class="main-content  mt-0">
    <section>
      <div class="page-header min-vh-100">
        <div class="container">
          <div class="row">
            <div class="col-xl-4 col-lg-5 col-md-7 d-flex flex-column mx-lg-0 mx-auto">
              <div class="card card-plain">
                <div class="card-header pb-0 text-start">
                  <h4 class="font-weight-bolder">Inicia Sesión</h4>
                  <p class="mb-0">Ingresa tu nick de usuario y clave</p>
                </div>
                <div class="card-body">
                  <form action="Ingreso" method="post">
                    <div class="mb-3">
                      <input type="text" name = "usu" class="form-control form-control-lg" placeholder="Usuario" aria-label="Email">
                    </div>
                    <div class="mb-3">
                      <input type="password"  name = "pass" class="form-control form-control-lg" placeholder="Clave" aria-label="Password">
                    </div>
                    <div class="d-flex justify-content-between align-items-center">
                      <div class="form-check form-switch mb-0">
                        <input class="form-check-input" type="checkbox" id="rememberMe">
                        <label class="form-check-label" for="rememberMe">Acuérdate de mí</label>
                      </div>
                      <a href="RecuperarClave.jsp" class="text-xs text-primary text-gradient font-weight-bold">
                        ¿Olvidaste tu contraseña?
                      </a>
                    </div>
                    <div class="text-center">
                      <button type="submit" class="form-control btn btn-lg btn-primary btn-lg w-100 mt-4 mb-0">Iniciar Sesión</button>
                    </div>
                  </form>
                </div>
                <div class="card-footer text-center pt-0 px-lg-2 px-1">
                  <p class="mb-4 text-sm mx-auto">
                    No tienes cuenta?
                    <a href="javascript:;" class="text-primary text-gradient font-weight-bold">Sign up</a>
                  </p>
                  <p class="mb-0 text-xs mx-auto">
                    <a href="javascript:;" class="text-muted" data-bs-toggle="modal" data-bs-target="#modalProteccionDatos">
                      <i class="fas fa-shield-alt me-1"></i>Aviso de Protección de Datos Personales
                    </a>
                  </p>
                </div>
              </div>
            </div>
            <div class="col-6 d-lg-flex d-none h-100 my-auto pe-0 position-absolute top-0 end-0 text-center justify-content-center flex-column">
              <div class="position-relative bg-gradient-primary h-100 m-3 px-7 border-radius-lg d-flex flex-column justify-content-center overflow-hidden" style="background-image: url('https://raw.githubusercontent.com/creativetimofficial/public-assets/master/argon-dashboard-pro/assets/img/signin-ill.jpg');
          background-size: cover;">
                <span class="mask bg-gradient-primary opacity-6"></span>
                <h4 class="mt-5 text-white font-weight-bolder position-relative">"Simplifica la coordinación, mejora la comunicación interna y eleva el rendimiento general de tu equipo."</h4>
                <p class="text-white position-relative">Descubre una forma más inteligente de gestionar tareas y potenciar la eficiencia con nuestra aplicación fácil de usar.</p>
                  
              </div>
            </div>
          </div>
        </div>
      </div>
       
    </section>
     
      
  </main>
  <!--   Core JS Files   -->
  <script src="assets/js/core/popper.min.js"></script>
  <script src="assets/js/core/bootstrap.min.js"></script>
  <script src="assets/js/plugins/perfect-scrollbar.min.js"></script>
  <script src="assets/js/plugins/smooth-scrollbar.min.js"></script>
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
  <script src="assets/js/argon-dashboard.min.js?v=2.0.4"></script>
  <% request.setAttribute("nv_modo", "login"); %><%@ include file="/_navidad.jspf" %>

  <!-- Modal: Aviso de Privacidad y Protección de Datos Personales -->
  <div class="modal fade" id="modalProteccionDatos" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="modalProteccionDatosLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
      <div class="modal-content">
        <div class="modal-header">
          <h5 class="modal-title" id="modalProteccionDatosLabel">
            <i class="fas fa-shield-alt text-success me-2"></i>Aviso de Privacidad y Protección de Datos Personales
          </h5>
        </div>
        <div class="modal-body text-start">
          <p>
            En cumplimiento de la <strong>Ley Orgánica de Protección de Datos Personales (LOPDP)</strong> del Ecuador,
            le informamos que los datos de acceso (usuario y contraseña) y la información generada durante el uso de
            <strong>ProMaNet</strong> serán tratados de forma confidencial y utilizados únicamente con fines de
            autenticación, auditoría y gestión interna de la organización.
          </p>
          <p>
            Sus datos no serán compartidos con terceros sin su consentimiento, salvo requerimiento de una autoridad
            competente. Usted puede ejercer sus derechos de acceso, rectificación, actualización o eliminación de
            sus datos personales contactando al administrador del sistema.
          </p>
          <p class="mb-0">
            Al continuar e iniciar sesión, usted reconoce haber sido informado sobre el tratamiento de sus datos
            personales conforme a este aviso.
          </p>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-success" data-bs-dismiss="modal">Entendido</button>
        </div>
      </div>
    </div>
  </div>
  <script>
    var modalProteccionDatos = new bootstrap.Modal(document.getElementById('modalProteccionDatos'));
    modalProteccionDatos.show();
  </script>
</body>
</html>
