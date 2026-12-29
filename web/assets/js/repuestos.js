/*
 * Repuestos y reparaciones de equipos (script 061). Lo usan la pantalla de atender ticket y la lista de equipos de Inventario.
 *   Repuestos.init({ctx:'/ProMaNet', gestionar:true|false});
 *   Repuestos.abrir(idEquipo, titulo, idSoporte)   -> historial del equipo (modal)
 *   Repuestos.nuevo(idEquipo, titulo, idSoporte)   -> formulario para registrar un repuesto (modal)
 * Botones con atributos data-rp-abrir / data-rp-nuevo y data-equipo, data-titulo, data-soporte se enlazan solos.
 * Las fotos se reducen en el navegador (max. 1600 px, JPEG) antes de subirlas, para no llenar la base de datos.
 */
var Repuestos = (function () {
    var cfg = { ctx: '', gestionar: false }, estado = { equipo: 0, titulo: '', soporte: '', volverALista: false, alGuardar: null };

    function $(id) { return document.getElementById(id); }
    function modal(id) { return window.bootstrap ? bootstrap.Modal.getOrCreateInstance($(id)) : null; }

    function cargarLista() {
        var c = $('rpLista');
        c.innerHTML = '<p class="text-secondary text-sm mb-0">Cargando...</p>';
        fetch(cfg.ctx + '/Inventario/INV_RepuestosEquipo.jsp?id=' + encodeURIComponent(estado.equipo) + (estado.soporte ? '&tk=' + encodeURIComponent(estado.soporte) : ''), { credentials: 'same-origin' })
            .then(function (r) { return r.text(); })
            .then(function (h) { c.innerHTML = h; })
            .catch(function () { c.innerHTML = '<p class="text-danger text-sm mb-0">No se pudo cargar el historial.</p>'; });
    }

    function abrir(idEquipo, titulo, idSoporte) {
        estado.equipo = idEquipo; estado.titulo = titulo || ''; estado.soporte = idSoporte || '';
        $('rpTitulo').textContent = estado.titulo;
        var b = $('rpBtnNuevo'); if (b) b.style.display = cfg.gestionar ? '' : 'none';
        cargarLista();
        var m = modal('modalRepuestos'); if (m) m.show(); else alert('No se pudo abrir la ventana (falta Bootstrap).');
    }

    function nuevo(idEquipo, titulo, idSoporte, desdeLista) {
        if (!cfg.gestionar) return;
        estado.equipo = idEquipo; estado.titulo = titulo || estado.titulo; estado.soporte = idSoporte || '';
        estado.volverALista = !!desdeLista;
        var f = $('rpForm'); f.reset();
        $('rpFecha').value = new Date().toISOString().slice(0, 10);
        $('rpCantidad').value = 1;
        $('rpEquipo').value = estado.equipo; $('rpSoporte').value = estado.soporte;
        $('rpTituloNuevo').textContent = estado.titulo;
        $('rpTicketInfo').style.display = estado.soporte ? '' : 'none';
        if (estado.soporte) $('rpTicketNum').textContent = '#' + estado.soporte;
        $('rpError').style.display = 'none'; $('rpTotal').textContent = ''; fichaVisible();
        if (desdeLista) { var l = modal('modalRepuestos'); if (l) l.hide(); }
        var m = modal('modalRepuestoNuevo'); if (m) m.show();
    }

    // Para MEMORIA o DISCO se ofrece actualizar la ficha del equipo (RAM / HDD)
    function fichaVisible() {
        var t = $('rpTipo').value, w = $('rpFichaWrap'); if (!w) return;
        w.style.display = (t === 'MEMORIA' || t === 'DISCO') ? '' : 'none';
        $('rpFichaLabel').textContent = t === 'MEMORIA' ? 'Nueva RAM en la ficha del equipo (opcional)' : 'Nuevo disco en la ficha del equipo (opcional)';
        $('rpFicha').placeholder = t === 'MEMORIA' ? 'Ej. 16 GB' : 'Ej. SSD 480 GB';
        if (t !== 'MEMORIA' && t !== 'DISCO') $('rpFicha').value = '';
    }

    function recalcular() {
        var c = parseInt($('rpCantidad').value, 10) || 0, v = parseFloat(String($('rpCosto').value).replace(',', '.'));
        $('rpTotal').textContent = (c > 0 && !isNaN(v)) ? 'Total: $' + (c * v).toFixed(2) : '';
    }

    // Reduce una foto: lado maximo 1600 px, JPEG 82 %
    function reducir(file) {
        return new Promise(function (ok, fail) {
            if (!/^image\//.test(file.type)) { fail(new Error('"' + file.name + '" no es una imagen.')); return; }
            var url = URL.createObjectURL(file), img = new Image();
            img.onload = function () {
                var max = 1600, w = img.naturalWidth, h = img.naturalHeight, k = Math.min(1, max / Math.max(w, h));
                var cv = document.createElement('canvas'); cv.width = Math.round(w * k); cv.height = Math.round(h * k);
                var cx = cv.getContext('2d'); cx.fillStyle = '#fff'; cx.fillRect(0, 0, cv.width, cv.height); cx.drawImage(img, 0, 0, cv.width, cv.height);
                URL.revokeObjectURL(url);
                cv.toBlob(function (b) { b ? ok(b) : fail(new Error('No se pudo procesar "' + file.name + '".')); }, 'image/jpeg', 0.82);
            };
            img.onerror = function () { URL.revokeObjectURL(url); fail(new Error('No se pudo leer "' + file.name + '".')); };
            img.src = url;
        });
    }

    function error(msg) { var e = $('rpError'); e.textContent = msg; e.style.display = ''; }

    function guardar(ev) {
        ev.preventDefault();
        var f = $('rpForm'); if (!f.reportValidity()) return;
        var btn = $('rpGuardar'); btn.disabled = true; var txt = btn.innerHTML; btn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Guardando...';
        $('rpError').style.display = 'none';
        var fd = new FormData();
        ['idEquipo', 'idSoporte', 'fecha', 'tipo', 'descripcion', 'cantidad', 'costo', 'proveedor', 'factura', 'garantia', 'observaciones', 'departamento', 'fichaNueva'].forEach(function (n) { fd.append(n, f.elements[n].value); });
        var tareas = [];
        [['fotoRepuesto', 'rpFotosRep'], ['fotoFactura', 'rpFotosFac']].forEach(function (p) {
            Array.prototype.forEach.call($(p[1]).files, function (file, i) {
                tareas.push(reducir(file).then(function (b) { fd.append(p[0], b, p[0] + (i + 1) + '.jpg'); }));
            });
        });
        Promise.all(tareas)
            .then(function () { return fetch(cfg.ctx + '/INV_RepuestoGuardar', { method: 'POST', body: fd, credentials: 'same-origin' }); })
            .then(function (r) { return r.json(); })
            .then(function (j) {
                btn.disabled = false; btn.innerHTML = txt;
                if (!j.ok) { error(j.error || 'No se pudo guardar.'); return; }
                var m = modal('modalRepuestoNuevo'); if (m) m.hide();
                if (typeof estado.alGuardar === 'function') { estado.alGuardar(); return; }
                if (estado.volverALista) abrir(estado.equipo, estado.titulo, estado.soporte); 
            })
            .catch(function (e) { btn.disabled = false; btn.innerHTML = txt; error(e && e.message ? e.message : 'No se pudo guardar. Revisa tu conexión.'); });
    }

    function post(accion, id, extra) {
        var fd = new URLSearchParams(); fd.append('accion', accion); fd.append('id', id);
        if (extra) Object.keys(extra).forEach(function (k) { fd.append(k, extra[k]); });
        return fetch(cfg.ctx + '/INV_RepuestoAccion', { method: 'POST', body: fd, credentials: 'same-origin', headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' } }).then(function (r) { return r.json(); });
    }

    function init(o) {
        cfg.ctx = o.ctx || ''; cfg.gestionar = !!o.gestionar; if (o.alGuardar) estado.alGuardar = o.alGuardar;
        if ($('rpForm')) {
            $('rpForm').addEventListener('submit', guardar);
            $('rpTipo').addEventListener('change', fichaVisible);
            $('rpCantidad').addEventListener('input', recalcular); $('rpCosto').addEventListener('input', recalcular);
            $('rpBtnNuevo').addEventListener('click', function () { nuevo(estado.equipo, estado.titulo, estado.soporte, true); });
            $('modalRepuestoNuevo').addEventListener('hidden.bs.modal', function () { if (estado.volverALista && !estado.alGuardar) abrir(estado.equipo, estado.titulo, estado.soporte); });
        }
        document.addEventListener('click', function (e) {
            var t = e.target.closest ? e.target : null; if (!t) return;
            var b = t.closest('[data-rp-abrir]'); if (b) { abrir(parseInt(b.getAttribute('data-equipo'), 10), b.getAttribute('data-titulo'), b.getAttribute('data-soporte')); return; }
            b = t.closest('[data-rp-nuevo]'); if (b) { nuevo(parseInt(b.getAttribute('data-equipo'), 10), b.getAttribute('data-titulo'), b.getAttribute('data-soporte'), false); return; }
            b = t.closest('.rp-foto'); if (b) { e.preventDefault(); verFoto(b.getAttribute('data-full')); return; }
            b = t.closest('.rp-del');
            if (b) { if (confirm('¿Anular este registro de repuesto? Dejará de contar en el total gastado.')) post('ELIMINAR', b.getAttribute('data-id')).then(function (j) { if (j.ok) { cargarLista(); if (estado.alGuardar) estado.alGuardar(); } else alert(j.error || 'No se pudo anular.'); }); return; }
            b = t.closest('.rp-valor');
            if (b) {
                var vv = prompt('Valor de compra del equipo en dólares (déjalo vacío para borrarlo):', b.getAttribute('data-actual') || '');
                if (vv === null) return;
                post('VALOR_EQUIPO', b.getAttribute('data-equipo'), { valor: vv }).then(function (j) { if (j.ok) { cargarLista(); if (estado.alGuardar) estado.alGuardar(); } else alert(j.error || 'No se pudo guardar el valor.'); });
                return;
            }
            b = t.closest('.rp-costo');
            if (b) {
                var v = prompt('Costo UNITARIO del repuesto en dólares (ej. 45.50):', b.getAttribute('data-actual') || '');
                if (v === null) return;
                post('COSTO', b.getAttribute('data-id'), { costo: v }).then(function (j) { if (j.ok) { cargarLista(); if (estado.alGuardar) estado.alGuardar(); } else alert(j.error || 'No se pudo guardar el costo.'); });
            }
        });
    }

    function verFoto(url) {
        var ov = document.createElement('div');
        ov.style.cssText = 'position:fixed;inset:0;z-index:2000;background:rgba(10,15,40,.85);display:flex;align-items:center;justify-content:center;padding:16px;cursor:zoom-out';
        ov.innerHTML = '<img src="' + url + '" style="max-width:96vw;max-height:94vh;border-radius:8px;box-shadow:0 10px 40px rgba(0,0,0,.5)">';
        ov.addEventListener('click', function () { ov.remove(); });
        document.body.appendChild(ov);
    }

    return { init: init, abrir: abrir, nuevo: nuevo };
})();
