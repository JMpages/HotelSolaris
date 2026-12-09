(function () {
    'use strict';
    function normalizar(valor) {
        return (valor || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
    }
    function iniciar() {
        var configuraciones = [
            ['tablaReservas', 'txtBuscarReserva', 'filtroTipo', 'reservas', true],
            ['tablaHabitaciones', 'txtBuscarHabitacion', 'filtroTipo', 'habitaciones', true],
            ['tablaClientes', 'clientSearchInput', 'filtroTipoDoc', 'clientes', false],
            ['tablaServicios', 'txtBuscar', 'filtroTipo', 'servicios', false]
        ];
        configuraciones.forEach(function (config) {
            var tabla = document.getElementById(config[0]);
            if (!tabla) return;
            var busqueda = document.getElementById(config[1]);
            var tipo = document.getElementById(config[2]);
            var estado = document.getElementById('filtroEstado');
            var estancia = document.getElementById('filtroEstancia');
            var cuerpo = tabla.querySelector('tbody');
            var filas = Array.from(cuerpo.rows).filter(function (fila) { return fila.hasAttribute('data-estado'); });
            Array.from(cuerpo.rows).filter(function (fila) { return !fila.hasAttribute('data-estado'); }).forEach(function (fila) { fila.remove(); });
            if (config[4]) {
                Array.from(new Set(filas.map(function (fila) { return fila.dataset.tipo; }).filter(Boolean))).sort().forEach(function (valor) {
                    tipo.add(new Option(valor, valor));
                });
            }
            var vacio = document.createElement('tr');
            vacio.className = 'empty-row';
            var celda = document.createElement('td');
            celda.colSpan = tabla.querySelectorAll('thead th').length;
            celda.textContent = 'No hay resultados para los filtros seleccionados.';
            vacio.appendChild(celda);
            cuerpo.appendChild(vacio);
            var contenedor = tabla.closest('.table-area').parentElement;
            var pie = contenedor.querySelector('.card-footer');
            var resumen = document.createElement('span');
            resumen.setAttribute('role', 'status');
            resumen.setAttribute('aria-live', 'polite');
            var pagina = 1;
            var tamano = 10;
            var anterior, siguiente, numero;
            if (pie) {
                pie.replaceChildren(resumen);
                var controles = document.createElement('div');
                controles.className = 'list-pagination';
                var etiqueta = document.createElement('label');
                etiqueta.textContent = 'Filas por página: ';
                var cantidad = document.createElement('select');
                cantidad.setAttribute('aria-label', 'Filas por página');
                [10, 25, 50].forEach(function (n) { cantidad.add(new Option(String(n), String(n))); });
                cantidad.addEventListener('change', function () { tamano = Number(cantidad.value); pagina = 1; mostrar(); });
                etiqueta.appendChild(cantidad);
                controles.appendChild(etiqueta);
                anterior = document.createElement('button');
                anterior.type = 'button'; anterior.textContent = 'Anterior';
                numero = document.createElement('output');
                numero.setAttribute('aria-label', 'Página actual');
                siguiente = document.createElement('button');
                siguiente.type = 'button'; siguiente.textContent = 'Siguiente';
                anterior.addEventListener('click', function () { pagina--; mostrar(); });
                siguiente.addEventListener('click', function () { pagina++; mostrar(); });
                controles.append(anterior, numero, siguiente);
                pie.appendChild(controles);
            }
            function mostrar() {
                var texto = normalizar(busqueda.value);
                var valorTipo = normalizar(tipo ? tipo.value : "");
                var valorEstado = normalizar(estado ? estado.value : "");
                var visibles = filas.filter(function (fila) {
                    return normalizar(fila.textContent).includes(texto) &&
                        (!valorTipo || normalizar(fila.dataset.tipo) === valorTipo) &&
                        (!valorEstado || normalizar(fila.dataset.estado) === valorEstado) &&
                        (!estancia || estancia.value !== "hoy" || fila.dataset.hospedado === "true");
                });
                var paginas = Math.max(1, Math.ceil(visibles.length / tamano));
                pagina = Math.max(1, Math.min(pagina, paginas));
                filas.forEach(function (fila) { fila.hidden = true; });
                visibles.slice((pagina - 1) * tamano, pagina * tamano).forEach(function (fila) { fila.hidden = false; });
                vacio.hidden = visibles.length > 0;
                var desde = visibles.length ? (pagina - 1) * tamano + 1 : 0;
                resumen.textContent = 'Mostrando ' + desde + ' a ' + Math.min(pagina * tamano, visibles.length) + ' de ' + visibles.length + ' ' + config[3];
                if (anterior) {
                    anterior.disabled = pagina === 1;
                    siguiente.disabled = pagina === paginas;
                    numero.textContent = pagina + ' / ' + paginas;
                }
            }
            [busqueda, tipo, estado, estancia].filter(Boolean).forEach(function (control) {
                control.addEventListener(control === busqueda ? 'input' : 'change', function () { pagina = 1; mostrar(); });
            });
            var limpiar = document.getElementById('limpiarFiltros');
            if (limpiar) limpiar.addEventListener('click', function () {
                busqueda.value = ''; if (tipo) tipo.value = ''; if (estado) estado.value = ''; if (estancia) estancia.value = ''; pagina = 1; mostrar();
            });
            mostrar();
        });
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', iniciar);
    else iniciar();
})();
