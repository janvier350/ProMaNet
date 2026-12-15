<%--
    Document   : sesionExpirada
    Pagina a la que se llega cuando la sesion caduco por inactividad (o se perdio al reiniciar el servidor).
    Autonoma: sin librerias ni servicios externos (el reloj usa la hora del navegador en zona de Guayaquil).
    "Iniciar sesion de nuevo" pasa por cerrar.jsp (limpia lo que quede de la sesion y manda al login).
--%>
<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ProMaNet | Sesión expirada</title>
    <link rel="icon" type="image/png" href="assets/img/promanet/favicon-64.png">
    <style>
        :root { --cian:#35D2E6; --marino:#12204F; --azul1:#16235A; --azul2:#1E3A94; --sub:#7FE2F1; --txt:#eef2ff; --suave:rgba(238,242,255,.72); }
        * { box-sizing:border-box; }
        html, body { height:100%; margin:0; }
        body {
            font-family:"Open Sans","Segoe UI",system-ui,-apple-system,Roboto,Arial,sans-serif; color:var(--txt);
            background:linear-gradient(135deg,var(--azul1) 0%,var(--azul2) 100%); background-color:var(--azul1);
            display:flex; align-items:center; justify-content:center; padding:24px 16px; overflow-x:hidden; position:relative;
        }
        /* luces de fondo */
        .orbe { position:fixed; border-radius:50%; filter:blur(70px); opacity:.45; pointer-events:none; animation:flota 14s ease-in-out infinite alternate; }
        .o1 { width:420px; height:420px; background:#35D2E6; top:-140px; left:-120px; opacity:.28; }
        .o2 { width:520px; height:520px; background:#5b6df0; bottom:-200px; right:-160px; animation-delay:-5s; }
        .o3 { width:260px; height:260px; background:#7FE2F1; bottom:12%; left:8%; opacity:.16; animation-delay:-9s; }
        @keyframes flota { from { transform:translate(0,0) scale(1); } to { transform:translate(30px,-24px) scale(1.08); } }

        .tarjeta {
            position:relative; z-index:1; width:100%; max-width:520px; text-align:center;
            background:rgba(255,255,255,.08); border:1px solid rgba(255,255,255,.22); border-radius:24px;
            backdrop-filter:blur(14px); -webkit-backdrop-filter:blur(14px);
            box-shadow:0 30px 80px rgba(5,10,40,.45); padding:34px 30px 26px; animation:entra .6s cubic-bezier(.2,.8,.2,1) both;
        }
        @keyframes entra { from { opacity:0; transform:translateY(18px) scale(.98); } to { opacity:1; transform:none; } }

        .marca { display:flex; align-items:center; justify-content:center; gap:10px; margin-bottom:22px; }
        .marca svg { width:44px; height:44px; }
        .marca b { font-size:19px; letter-spacing:.16em; }
        .marca small { display:block; font-size:10px; letter-spacing:.22em; color:var(--sub); font-weight:600; margin-top:2px; }

        /* reloj animado */
        .reloj { width:92px; height:92px; margin:0 auto 16px; position:relative; }
        .reloj svg { width:100%; height:100%; overflow:visible; }
        .reloj .aguja-m { transform-origin:50px 50px; animation:gira 6s linear infinite; }
        .reloj .aguja-h { transform-origin:50px 50px; animation:gira 72s linear infinite; }
        @keyframes gira { to { transform:rotate(360deg); } }
        .reloj .pulso { position:absolute; inset:-6px; border-radius:50%; border:2px solid rgba(53,210,230,.55); animation:pulso 2.4s ease-out infinite; }
        @keyframes pulso { from { transform:scale(.92); opacity:.9; } to { transform:scale(1.3); opacity:0; } }

        h1 { font-size:28px; line-height:1.2; margin:0 0 10px; font-weight:800; letter-spacing:-.01em; }
        .sub { margin:0 auto 20px; max-width:400px; color:var(--suave); font-size:15px; line-height:1.55; }

        .hora { display:inline-flex; flex-direction:column; align-items:center; gap:2px; padding:10px 22px; margin-bottom:22px; border-radius:14px; background:rgba(8,16,60,.35); border:1px solid rgba(255,255,255,.14); }
        .hora .h { font-size:28px; font-weight:700; font-variant-numeric:tabular-nums; letter-spacing:.02em; }
        .hora .h i { font-style:normal; font-size:13px; font-weight:600; color:var(--sub); margin-left:4px; }
        .hora .f { font-size:12px; color:var(--suave); }
        .hora .f::first-letter { text-transform:uppercase; }
        .hora .z { font-size:10px; letter-spacing:.18em; color:var(--sub); text-transform:uppercase; font-weight:600; }

        .boton {
            display:inline-flex; align-items:center; justify-content:center; gap:10px; width:100%; max-width:330px; padding:14px 22px;
            font-size:16px; font-weight:700; color:var(--marino); text-decoration:none; border:0; border-radius:14px; cursor:pointer;
            background:linear-gradient(135deg,#6fe9f7,var(--cian)); box-shadow:0 10px 26px rgba(53,210,230,.35); transition:transform .15s, box-shadow .15s;
        }
        .boton:hover, .boton:focus-visible { transform:translateY(-2px); box-shadow:0 14px 32px rgba(53,210,230,.5); outline:none; }
        .boton svg { width:19px; height:19px; }

        .auto { margin:16px auto 0; max-width:330px; font-size:12px; color:var(--suave); }
        .auto .barra { height:4px; border-radius:4px; background:rgba(255,255,255,.16); overflow:hidden; margin-bottom:7px; }
        .auto .barra span { display:block; height:100%; width:100%; background:var(--cian); transform-origin:left; }
        .auto a { color:var(--sub); text-decoration:underline; cursor:pointer; margin-left:4px; }

        .porque { margin-top:22px; padding-top:16px; border-top:1px solid rgba(255,255,255,.14); text-align:left; font-size:12.5px; color:var(--suave); line-height:1.55; }
        .porque b { display:block; color:var(--txt); font-size:12px; letter-spacing:.08em; text-transform:uppercase; margin-bottom:5px; }
        .porque ul { margin:0; padding-left:18px; }
        .pie { margin-top:16px; font-size:11px; color:rgba(238,242,255,.5); }

        @media (max-width:480px) { .tarjeta { padding:28px 20px 22px; border-radius:20px; } h1 { font-size:24px; } .hora .h { font-size:24px; } }
        @media (prefers-reduced-motion: reduce) { .orbe, .reloj .aguja-m, .reloj .aguja-h, .reloj .pulso, .tarjeta { animation:none !important; } }
    </style>
</head>
<body>
    <div class="orbe o1"></div><div class="orbe o2"></div><div class="orbe o3"></div>

    <main class="tarjeta" role="alert" aria-live="polite">
        <div class="marca">
            <svg viewBox="0 0 160 160" aria-hidden="true">
                <circle cx="80" cy="80" r="78" fill="rgba(255,255,255,0.06)" stroke="rgba(255,255,255,0.3)" stroke-width="3"/>
                <rect x="48" y="48" width="64" height="64" rx="16" fill="#35D2E6"/>
                <g transform="translate(80 80) scale(1.3) translate(-82.5 -80)"><path d="M70 94V66H86Q95 66 95 75Q95 84 86 84H70" fill="none" stroke="#12204F" stroke-width="4.2" stroke-linecap="round" stroke-linejoin="round"/>
                <circle cx="70" cy="94" r="4.4" fill="#12204F"/><circle cx="95" cy="75" r="4.4" fill="#12204F"/></g>
            </svg>
            <div style="text-align:left"><b>PROMANET</b><small>GESTIÓN CORPORATIVA</small></div>
        </div>

        <div class="reloj" aria-hidden="true">
            <span class="pulso"></span>
            <svg viewBox="0 0 100 100">
                <circle cx="50" cy="50" r="46" fill="rgba(8,16,60,.45)" stroke="#35D2E6" stroke-width="3.5"/>
                <g stroke="rgba(255,255,255,.6)" stroke-width="2.4" stroke-linecap="round">
                    <line x1="50" y1="9" x2="50" y2="16"/><line x1="91" y1="50" x2="84" y2="50"/><line x1="50" y1="91" x2="50" y2="84"/><line x1="9" y1="50" x2="16" y2="50"/>
                </g>
                <line class="aguja-h" x1="50" y1="50" x2="50" y2="29" stroke="#ffffff" stroke-width="4.2" stroke-linecap="round"/>
                <line class="aguja-m" x1="50" y1="50" x2="50" y2="19" stroke="#35D2E6" stroke-width="3" stroke-linecap="round"/>
                <circle cx="50" cy="50" r="4.5" fill="#ffffff"/>
            </svg>
        </div>

        <h1>Tu sesión ha expirado</h1>
        <p class="sub">Pasó un tiempo sin actividad y, por tu seguridad, cerramos tu sesión. Vuelve a ingresar para continuar.</p>

        <div class="hora" aria-label="Hora actual en Guayaquil">
            <span class="z">Hora en Guayaquil</span>
            <span class="h" id="reloj">--:--:--<i></i></span>
            <span class="f" id="fecha"></span>
        </div>

        <div>
            <a class="boton" id="volver" href="cerrar.jsp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                Iniciar sesión de nuevo
            </a>
        </div>

        <div class="auto" id="auto">
            <div class="barra"><span id="progreso"></span></div>
            Te llevamos al inicio en <b id="seg">45</b> s.<a id="cancelar" role="button" tabindex="0">Quedarme aquí</a>
        </div>

        <div class="porque">
            <b>¿Por qué pasa?</b>
            <ul>
                <li>Estuviste un rato sin usar ProMaNet.</li>
                <li>Se cerró la sesión desde otra pestaña o equipo.</li>
                <li>El sistema se reinició por mantenimiento.</li>
            </ul>
        </div>
        <div class="pie">© <span id="anio"></span> ProMaNet · Latinconsulting</div>
    </main>

    <script>
    (function () {
        var TZ = 'America/Guayaquil';
        function $(id) { return document.getElementById(id); }
        $('anio').textContent = new Date().getFullYear();

        // Reloj en hora de Guayaquil, con la hora del navegador (sin servicios externos)
        function tic() {
            try {
                var d = new Date();
                var h = new Intl.DateTimeFormat('es-EC', {timeZone: TZ, hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: true}).formatToParts(d);
                var hh = '', mm = '', ss = '', ap = '';
                h.forEach(function (p) { if (p.type === 'hour') hh = p.value; else if (p.type === 'minute') mm = p.value; else if (p.type === 'second') ss = p.value; else if (p.type === 'dayPeriod') ap = p.value.replace(/\./g, '').replace(/\s/g, ''); });
                $('reloj').innerHTML = hh + ':' + mm + ':' + ss + '<i>' + ap + '</i>';
                $('fecha').textContent = new Intl.DateTimeFormat('es-EC', {timeZone: TZ, weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'}).format(d);
            } catch (e) {
                var f = new Date(); $('reloj').textContent = f.toLocaleTimeString(); $('fecha').textContent = f.toLocaleDateString();
            }
        }
        tic(); setInterval(tic, 1000);

        // Redireccion automatica al login, cancelable
        var TOTAL = 45, resta = TOTAL, activo = true, destino = $('volver').getAttribute('href');
        var barra = $('progreso'), seg = $('seg');
        var timer = setInterval(function () {
            if (!activo) return;
            resta--; seg.textContent = Math.max(resta, 0); barra.style.transform = 'scaleX(' + Math.max(resta, 0) / TOTAL + ')';
            if (resta <= 0) { clearInterval(timer); location.href = destino; }
        }, 1000);
        barra.style.transition = 'transform 1s linear';
        function cancelar() { activo = false; clearInterval(timer); $('auto').style.display = 'none'; }
        $('cancelar').addEventListener('click', cancelar);
        $('cancelar').addEventListener('keydown', function (e) { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); cancelar(); } });
    })();
    </script>
</body>
</html>
