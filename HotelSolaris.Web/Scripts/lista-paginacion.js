(function () {
    var estados = {};

    function obtenerFilas(tabla) {
        return Array.prototype.slice.call(tabla.querySelectorAll('tbody tr'))
            .filter(function (fila) { return !fila.classList.contains('empty-row'); });
    }

    function textoResumen(inicio, fin, total, etiqueta) {
        if (total === 0) {
            return 'Mostrando 0 ' + etiqueta;
        }
        return 'Mostrando ' + inicio + ' a ' + fin + ' de ' + total + ' ' + etiqueta;
    }

    function renderizar(idTabla) {
        var estado = estados[idTabla];
        if (!estado) return;

        var filas = obtenerFilas(estado.tabla);
        var visibles = filas.filter(estado.filtro);
        var totalPaginas = Math.max(1, Math.ceil(visibles.length / estado.tamano));

        if (estado.pagina > totalPaginas) estado.pagina = totalPaginas;
        if (estado.pagina < 1) estado.pagina = 1;

        var inicioIndice = (estado.pagina - 1) * estado.tamano;
        var finIndice = inicioIndice + estado.tamano;

        filas.forEach(function (fila) { fila.style.display = 'none'; });
        visibles.slice(inicioIndice, finIndice).forEach(function (fila) { fila.style.display = ''; });

        if (estado.resumen) {
            var inicio = visibles.length === 0 ? 0 : inicioIndice + 1;
            var fin = Math.min(finIndice, visibles.length);
            estado.resumen.textContent = textoResumen(inicio, fin, visibles.length, estado.etiqueta);
        }

        if (estado.numeroPagina) {
            estado.numeroPagina.textContent = String(estado.pagina);
        }

        if (estado.anterior) {
            estado.anterior.classList.toggle('disabled', estado.pagina <= 1);
            estado.anterior.setAttribute('aria-disabled', estado.pagina <= 1 ? 'true' : 'false');
        }

        if (estado.siguiente) {
            estado.siguiente.classList.toggle('disabled', estado.pagina >= totalPaginas);
            estado.siguiente.setAttribute('aria-disabled', estado.pagina >= totalPaginas ? 'true' : 'false');
        }
    }

    function inicializarTabla(tabla) {
        if (!tabla.id || estados[tabla.id]) return;

        var contenedor = tabla.closest('section') || tabla.parentElement;
        var pager = contenedor ? contenedor.querySelector('.pager') : null;
        var enlaces = pager ? pager.querySelectorAll('a') : [];
        var numeroPagina = pager ? pager.querySelector('.active-page') : null;
        var resumenId = tabla.getAttribute('data-summary-target');

        estados[tabla.id] = {
            tabla: tabla,
            tamano: parseInt(tabla.getAttribute('data-page-size'), 10) || 7,
            etiqueta: tabla.getAttribute('data-item-label') || 'registros',
            filtro: function () { return true; },
            pagina: 1,
            resumen: resumenId ? document.getElementById(resumenId) : null,
            anterior: enlaces.length > 0 ? enlaces[0] : null,
            siguiente: enlaces.length > 1 ? enlaces[1] : null,
            numeroPagina: numeroPagina
        };

        if (estados[tabla.id].anterior) {
            estados[tabla.id].anterior.addEventListener('click', function (evento) {
                evento.preventDefault();
                estados[tabla.id].pagina -= 1;
                renderizar(tabla.id);
            });
        }

        if (estados[tabla.id].siguiente) {
            estados[tabla.id].siguiente.addEventListener('click', function (evento) {
                evento.preventDefault();
                estados[tabla.id].pagina += 1;
                renderizar(tabla.id);
            });
        }

        renderizar(tabla.id);
    }

    window.HotelSolarisPagination = {
        init: function () {
            document.querySelectorAll('table[data-page-size]').forEach(inicializarTabla);
        },
        setFilter: function (idTabla, filtro) {
            if (!estados[idTabla]) {
                var tabla = document.getElementById(idTabla);
                if (tabla) inicializarTabla(tabla);
            }

            if (!estados[idTabla]) return;
            estados[idTabla].filtro = filtro || function () { return true; };
            estados[idTabla].pagina = 1;
            renderizar(idTabla);
        }
    };

    document.addEventListener('DOMContentLoaded', function () {
        window.HotelSolarisPagination.init();
    });
})();
