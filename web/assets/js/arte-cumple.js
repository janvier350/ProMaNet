/*
 * Arte de cumpleanos (imagen o GIF por usuario): preparacion en el navegador y subida al servlet /ArteCumple.
 *  - PNG/JPG que ya esten bien (hasta 6 MB y 1200 px de ancho) se suben tal cual; WebP o imagenes mas grandes se
 *    convierten a JPG de hasta 1080 px de ancho (Outlook y varios correos no muestran WebP). Un WebP animado queda
 *    como imagen fija: para que se mueva hay que subir un GIF.
 *  - Los GIF (animados) se suben sin tocar, hasta 6 MB.
 * Uso: ArteCumple.base = '' (paginas en la raiz) o '../' (paginas en una carpeta); luego ArteCumple.subir(archivo, idUsuario|null).
 */
(function (w) {
    var MAX = 6 * 1024 * 1024, ANCHO_OK = 1200, ANCHO_MAX = 1080;
    var MESES = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    var A = {base: ''};

    function preparar(file) {
        return new Promise(function (ok, no) {
            if (!file) return no('Elige un archivo.');
            var t = (file.type || '').toLowerCase();
            if (!/^image\/(png|jpe?g|gif|webp)$/.test(t)) return no('Formato no válido. Usa PNG, JPG, GIF o WebP.');
            if (t === 'image/gif') return file.size > MAX ? no('El GIF pesa más de 6 MB. Redúzcalo antes de subirlo.') : ok({blob: file, nombre: file.name});
            var url = URL.createObjectURL(file), img = new Image();
            img.onload = function () {
                URL.revokeObjectURL(url);
                if ((t === 'image/png' || t === 'image/jpeg' || t === 'image/jpg') && file.size <= MAX && img.naturalWidth <= ANCHO_OK) return ok({blob: file, nombre: file.name});
                var esc = Math.min(1, ANCHO_MAX / img.naturalWidth), c = document.createElement('canvas');
                c.width = Math.round(img.naturalWidth * esc); c.height = Math.round(img.naturalHeight * esc);
                var x = c.getContext('2d'); x.fillStyle = '#fff'; x.fillRect(0, 0, c.width, c.height); x.drawImage(img, 0, 0, c.width, c.height);
                (function intentar(q) {
                    c.toBlob(function (b) {
                        if (!b) return no('No se pudo procesar la imagen.');
                        if (b.size > MAX && q > 0.5) return intentar(q - 0.15);
                        if (b.size > MAX) return no('La imagen es demasiado pesada.');
                        ok({blob: b, nombre: file.name.replace(/\.[^.]+$/, '') + '.jpg'});
                    }, 'image/jpeg', q);
                })(0.9);
            };
            img.onerror = function () { URL.revokeObjectURL(url); no('No se pudo leer la imagen.'); };
            img.src = url;
        });
    }

    function pedir(cuerpo, conArchivo) {
        var op = {method: 'POST', credentials: 'same-origin', body: cuerpo};
        if (!conArchivo) op.headers = {'Content-Type': 'application/x-www-form-urlencoded'};
        return fetch(A.base + 'ArteCumple', op).then(function (r) { return r.json(); }).catch(function () { return {ok: false, error: 'No se pudo comunicar con el servidor.'}; });
    }
    function form(o) { var b = new URLSearchParams(); Object.keys(o).forEach(function (k) { if (o[k] != null) b.append(k, o[k]); }); return b.toString(); }

    /** Prepara y sube el archivo. idUsuario null = temporal (usuario que aun no existe). Devuelve {ok, msg|error, bytes}. */
    A.subir = function (file, idUsuario) {
        return preparar(file).then(function (r) {
            var fd = new FormData(); fd.append('archivo', r.blob, r.nombre); if (idUsuario) fd.append('idUsuario', idUsuario);
            return pedir(fd, true);
        }, function (msg) { return {ok: false, error: msg}; });
    };
    A.cumple = function (id, mes, dia) { return pedir(form({accion: 'cumple', idUsuario: id, mes: mes, dia: dia})); };
    A.quitar = function (id) { return pedir(form({accion: 'quitar', idUsuario: id})); };
    A.quitarTemp = function () { return pedir(form({accion: 'quitarTemp'})); };
    A.prueba = function (id) { return pedir(form({accion: 'prueba', idUsuario: id})); };
    A.info = function (id) { return fetch(A.base + 'ArteCumple?info=' + id, {credentials: 'same-origin', cache: 'no-store'}).then(function (r) { return r.json(); }).catch(function () { return {ok: false}; }); };
    A.url = function (id) { return A.base + 'ArteCumple?id=' + id + '&v=' + Date.now(); };
    A.urlTemp = function () { return A.base + 'ArteCumple?temp=1&v=' + Date.now(); };
    A.kb = function (b) { return b >= 1048576 ? (b / 1048576).toFixed(1) + ' MB' : Math.max(1, Math.round(b / 1024)) + ' KB'; };
    /** Llena los selectores de dia (1-31) y mes. */
    A.llenarFecha = function (selDia, selMes) {
        var d = '<option value="">Día</option>', m = '<option value="">Mes</option>', i;
        for (i = 1; i <= 31; i++) d += '<option value="' + i + '">' + i + '</option>';
        for (i = 0; i < 12; i++) m += '<option value="' + (i + 1) + '">' + MESES[i] + '</option>';
        selDia.innerHTML = d; selMes.innerHTML = m;
    };
    w.ArteCumple = A;
})(window);
